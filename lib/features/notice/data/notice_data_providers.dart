import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/debug/debug_switches.dart';
import '../../../core/storage/shared_preferences_provider.dart';
import '../domain/notice_repository.dart';
import 'datasources/notice_local_data_source.dart';
import 'datasources/notice_remote_data_source.dart';
import 'mock/mock_notice_adapter.dart';
import 'mock/notice_mock_server.dart';
import 'repositories/notice_repository_impl.dart';

part 'notice_data_providers.g.dart';

@Riverpod(keepAlive: true)
NoticeMockServer noticeMockServer(Ref ref) =>
    NoticeMockServer(bundle: rootBundle);

@Riverpod(keepAlive: true)
Dio noticeDio(Ref ref) {
  final dio = Dio(BaseOptions(baseUrl: 'https://mock.notice101.local'));
  dio.httpClientAdapter = MockNoticeAdapter(
    server: ref.watch(noticeMockServerProvider),
    debugSwitches: ref.watch(debugSwitchesProvider),
  );
  ref.onDispose(dio.close);
  return dio;
}

/// The real [NoticeRepository]. `main.dart` binds the domain provider to this.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepositoryImpl(Ref ref) => NoticeRepositoryImpl(
  remote: NoticeRemoteDataSource(ref.watch(noticeDioProvider)),
  local: NoticeLocalDataSource(ref.watch(sharedPreferencesProvider)),
);
