import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import '../../domain/notice_repository.dart';

part 'notices_controller.g.dart';

/// What happened to an optimistic save.
enum SaveResult {
  /// The server confirmed it.
  saved,

  /// The server refused it and the change was rolled back.
  rolledBack,

  /// Nothing to do: already in that state, or the same save is in flight.
  skipped,
}

/// Owns the notice list. Read changes are optimistic: the UI updates at once,
/// then rolls back if the save fails.
@Riverpod(keepAlive: true)
class NoticesController extends _$NoticesController {
  /// Read flags we have shown optimistically but the server has not
  /// confirmed yet. Doubles as the double-tap guard.
  final _inFlight = <String, bool>{};

  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticeFeed> build() =>
      ref.watch(noticeRepositoryProvider).fetchNotices();

  /// Full reload that shows the skeleton. Used by Retry on the error state.
  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repository.fetchNotices);
  }

  /// Pull to refresh. Keeps the current list on screen and returns false if
  /// the refresh failed, so the screen can say so without losing the list.
  Future<bool> refresh() async {
    if (!state.hasValue) {
      await reload();
      return !state.hasError;
    }
    try {
      final feed = await _repository.fetchNotices();
      state = AsyncData(_applyInFlight(feed));
      return true;
    } on Object {
      return false;
    }
  }

  bool isSaving(String id) => _inFlight.containsKey(id);

  Future<SaveResult> markRead(String id) => _setRead(id, isRead: true);

  Future<SaveResult> markUnread(String id) => _setRead(id, isRead: false);

  Future<SaveResult> _setRead(String id, {required bool isRead}) async {
    final notice = _find(id);
    if (notice == null || notice.isRead == isRead || isSaving(id)) {
      return SaveResult.skipped;
    }

    _inFlight[id] = isRead;
    _patch({id: isRead});
    try {
      if (isRead) {
        await _repository.markRead(id);
      } else {
        await _repository.markUnread(id);
      }
      return SaveResult.saved;
    } on Object {
      _patch({id: !isRead});
      return SaveResult.rolledBack;
    } finally {
      _inFlight.remove(id);
    }
  }

  Future<SaveResult> markAllRead() async {
    final unreadIds = [
      for (final notice in state.value?.notices ?? const <Notice>[])
        if (!notice.isRead && !isSaving(notice.id)) notice.id,
    ];
    if (unreadIds.isEmpty) return SaveResult.skipped;

    for (final id in unreadIds) {
      _inFlight[id] = true;
    }
    _patch({for (final id in unreadIds) id: true});
    try {
      await _repository.markAllRead();
      return SaveResult.saved;
    } on Object {
      _patch({for (final id in unreadIds) id: false});
      return SaveResult.rolledBack;
    } finally {
      unreadIds.forEach(_inFlight.remove);
    }
  }

  Notice? _find(String id) {
    for (final notice in state.value?.notices ?? const <Notice>[]) {
      if (notice.id == id) return notice;
    }
    return null;
  }

  void _patch(Map<String, bool> readFlags) {
    final feed = state.value;
    if (feed == null) return;
    state = AsyncData(
      feed.copyWith(
        notices: [
          for (final notice in feed.notices)
            readFlags.containsKey(notice.id)
                ? notice.copyWith(isRead: readFlags[notice.id]!)
                : notice,
        ],
      ),
    );
  }

  /// A refresh that lands while a save is in flight must not undo the
  /// optimistic state.
  NoticeFeed _applyInFlight(NoticeFeed feed) {
    if (_inFlight.isEmpty) return feed;
    return feed.copyWith(
      notices: [
        for (final notice in feed.notices)
          _inFlight.containsKey(notice.id)
              ? notice.copyWith(isRead: _inFlight[notice.id]!)
              : notice,
      ],
    );
  }
}
