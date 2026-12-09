import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice_failure.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice_repository.dart';
import 'package:ten_minute_school_task/features/notice/presentation/controllers/notice_view_state.dart';
import 'package:ten_minute_school_task/features/notice/presentation/controllers/notices_controller.dart';

Notice _notice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: DateTime(2026, 1, 1),
  isRead: isRead,
);

/// Saves wait on [gate], so a test can look at the optimistic state before
/// the "server" answers.
class _FakeRepository implements NoticeRepository {
  _FakeRepository(this.notices);

  final List<Notice> notices;
  Completer<void> gate = Completer<void>();
  bool failSaves = false;
  int saveCalls = 0;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async =>
      NoticeFeed(serverTime: DateTime(2026, 1, 2), notices: notices);

  Future<void> _save() async {
    saveCalls++;
    await gate.future;
    if (failSaves) throw const NoticeServerFailure();
  }

  @override
  Future<void> markRead(String id) => _save();

  @override
  Future<void> markUnread(String id) => _save();

  @override
  Future<int> markAllRead() async {
    await _save();
    return notices.length;
  }
}

void main() {
  late _FakeRepository repository;
  late ProviderContainer container;

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);

  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .requireValue
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;

  setUp(() async {
    repository = _FakeRepository([
      _notice('a'),
      _notice('b'),
      _notice('c', isRead: true),
    ]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(unreadCountProvider, (_, _) {});
    await container.read(noticesControllerProvider.future);
  });

  tearDown(() => container.dispose());

  test('marks read optimistically and the badge counts down at once', () async {
    expect(container.read(unreadCountProvider), 2);

    final save = controller().markRead('a');

    expect(isRead('a'), isTrue);
    expect(container.read(unreadCountProvider), 1);

    repository.gate.complete();
    expect(await save, SaveResult.saved);
    expect(isRead('a'), isTrue);
  });

  test('rolls back when the save fails', () async {
    repository.failSaves = true;

    final save = controller().markRead('a');
    expect(isRead('a'), isTrue);

    repository.gate.complete();
    expect(await save, SaveResult.rolledBack);
    expect(isRead('a'), isFalse);
    expect(container.read(unreadCountProvider), 2);
  });

  test('ignores a double tap while the save is in flight', () async {
    final first = controller().markRead('a');
    final second = controller().markRead('a');

    expect(await second, SaveResult.skipped);
    repository.gate.complete();
    expect(await first, SaveResult.saved);
    expect(repository.saveCalls, 1);
  });

  test('mark all read rolls back only what it changed', () async {
    repository.failSaves = true;

    final save = controller().markAllRead();
    expect(container.read(unreadCountProvider), 0);

    repository.gate.complete();
    expect(await save, SaveResult.rolledBack);
    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    expect(isRead('c'), isTrue);
  });

  test(
    'unread filter keeps the open notice visible after it is read',
    () async {
      container.listen(visibleNoticesProvider, (_, _) {});
      container
          .read(selectedFilterProvider.notifier)
          .select(NoticeFilter.unread);
      container.read(expandedNoticeProvider.notifier).toggle('a');

      repository.gate.complete();
      await controller().markRead('a');

      final ids = container.read(visibleNoticesProvider).map((n) => n.id);
      expect(ids, ['a', 'b']);
    },
  );
}
