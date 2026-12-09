import 'package:dio/dio.dart';

import '../models/notice_dto.dart';

class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<NoticesResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    return NoticesResponseDto.fromJson(response.data!);
  }

  Future<void> markRead(String id) =>
      _dio.post<Map<String, dynamic>>('/notices/$id/read');

  Future<void> markUnread(String id) =>
      _dio.post<Map<String, dynamic>>('/notices/$id/unread');

  Future<int> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    return response.data!['updated'] as int;
  }
}
