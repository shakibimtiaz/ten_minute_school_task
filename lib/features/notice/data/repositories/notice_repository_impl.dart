import 'package:dio/dio.dart';

import '../../domain/notice.dart';
import '../../domain/notice_failure.dart';
import '../../domain/notice_repository.dart';
import '../datasources/notice_local_data_source.dart';
import '../datasources/notice_remote_data_source.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remote,
    required NoticeLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final NoticeRemoteDataSource _remote;
  final NoticeLocalDataSource _local;

  /// Every id seen so far, so "read all" can be stored locally too.
  final _knownIds = <String>{};

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    final response = await _guard(
      () => _remote.fetchNotices(unreadOnly: unreadOnly),
    );
    final flags = _local.readFlags();

    final notices = <Notice>[];
    for (final dto in response.notices) {
      _knownIds.add(dto.id);
      final notice = dto.toDomain();
      // A flag saved on this device wins over the fresh mock server.
      final isRead = flags[notice.id] ?? notice.isRead;
      if (unreadOnly && isRead) continue;
      notices.add(notice.copyWith(isRead: isRead));
    }

    return NoticeFeed(
      serverTime: DateTime.parse(response.serverTime),
      notices: notices,
    );
  }

  @override
  Future<void> markRead(String id) async {
    await _guard(() => _remote.markRead(id));
    await _local.saveReadFlags({id: true});
  }

  @override
  Future<void> markUnread(String id) async {
    await _guard(() => _remote.markUnread(id));
    await _local.saveReadFlags({id: false});
  }

  @override
  Future<int> markAllRead() async {
    final updated = await _guard(_remote.markAllRead);
    await _local.saveReadFlags({for (final id in _knownIds) id: true});
    return updated;
  }

  /// Turns transport errors into domain failures.
  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NoticeNetworkFailure(),
        _ => const NoticeServerFailure(),
      };
    } on FormatException {
      throw const NoticeServerFailure();
    } on TypeError {
      throw const NoticeServerFailure();
    }
  }
}
