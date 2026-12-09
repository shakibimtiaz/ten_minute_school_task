import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_minute_school_task/core/debug/debug_switches.dart';
import 'package:ten_minute_school_task/features/notice/data/datasources/notice_local_data_source.dart';
import 'package:ten_minute_school_task/features/notice/data/datasources/notice_remote_data_source.dart';
import 'package:ten_minute_school_task/features/notice/data/mock/mock_notice_adapter.dart';
import 'package:ten_minute_school_task/features/notice/data/mock/notice_mock_server.dart';
import 'package:ten_minute_school_task/features/notice/data/repositories/notice_repository_impl.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice_failure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DebugSwitches debug;
  late bool online;

  /// A fresh mock server each time, like an app restart.
  Future<NoticeRepositoryImpl> buildRepository() async {
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..httpClientAdapter = MockNoticeAdapter(
        server: NoticeMockServer(bundle: rootBundle),
        debugSwitches: debug,
        isOnline: () async => online,
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      );
    return NoticeRepositoryImpl(
      remote: NoticeRemoteDataSource(dio),
      local: NoticeLocalDataSource(await SharedPreferences.getInstance()),
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debug = DebugSwitches();
    online = true;
  });

  test('loads the 12 mock notices, newest first', () async {
    final feed = await (await buildRepository()).fetchNotices();

    expect(feed.notices, hasLength(12));
    final times = feed.notices.map((n) => n.publishedAt).toList();
    for (var i = 1; i < times.length; i++) {
      expect(times[i - 1].isBefore(times[i]), isFalse);
    }
  });

  test('the unread filter returns only unread notices', () async {
    final feed = await (await buildRepository()).fetchNotices(unreadOnly: true);

    expect(feed.notices, isNotEmpty);
    expect(feed.notices.every((n) => !n.isRead), isTrue);
  });

  test('read state survives an app restart', () async {
    final first = await buildRepository();
    final unreadId = (await first.fetchNotices(
      unreadOnly: true,
    )).notices.first.id;
    await first.markRead(unreadId);

    final afterRestart = await (await buildRepository()).fetchNotices();
    expect(
      afterRestart.notices.firstWhere((n) => n.id == unreadId).isRead,
      isTrue,
    );
  });

  test('the debug switch fails the next save exactly once', () async {
    final repository = await buildRepository();
    debug.failNextSave();

    await expectLater(
      repository.markRead('n_001'),
      throwsA(isA<NoticeServerFailure>()),
    );
    await expectLater(repository.markRead('n_001'), completes);
  });

  test('no internet surfaces as a network failure', () async {
    online = false;

    await expectLater(
      (await buildRepository()).fetchNotices(),
      throwsA(isA<NoticeNetworkFailure>()),
    );
  });
}
