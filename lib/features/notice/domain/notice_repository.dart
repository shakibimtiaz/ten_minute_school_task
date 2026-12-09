import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notice_repository.g.dart';

/// The contract the presentation layer depends on. Every method throws a
/// `NoticeFailure` when it cannot finish.
abstract interface class NoticeRepository {
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false});

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  /// Returns how many notices the server updated.
  Future<int> markAllRead();
}

/// Bound to the real implementation in `main.dart`, so screens never import
/// the data layer.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) {
  throw UnimplementedError('noticeRepositoryProvider must be overridden');
}
