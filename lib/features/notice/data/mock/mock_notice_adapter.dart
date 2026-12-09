import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/debug/debug_switches.dart';
import 'notice_mock_server.dart';

/// A Dio [HttpClientAdapter] that answers the notice endpoints from
/// [NoticeMockServer] instead of the network.
///
/// | Call                          | Returns                          |
/// | ----------------------------- | -------------------------------- |
/// | GET  /notices                 | { server_time, notices: [...] }  |
/// | GET  /notices?filter=unread   | same shape, unread only          |
/// | POST /notices/{id}/read       | { id, is_read: true }            |
/// | POST /notices/{id}/unread     | { id, is_read: false } (swipe)   |
/// | POST /notices/read-all        | { updated: count }               |
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required NoticeMockServer server,
    required DebugSwitches debugSwitches,
    Future<bool> Function()? isOnline,
    this.loadDelay = const Duration(seconds: 5),
    this.saveDelay = const Duration(milliseconds: 600),
  }) : _server = server,
       _debug = debugSwitches,
       _isOnline = isOnline ?? _hasInternet;

  final NoticeMockServer _server;
  final DebugSwitches _debug;
  final Future<bool> Function() _isOnline;

  /// Long enough to see the skeleton, as the brief asks.
  final Duration loadDelay;
  final Duration saveDelay;

  static final _readPath = RegExp(r'^/notices/([^/]+)/(read|unread)$');

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isGet = options.method == 'GET';
    await Future<void>.delayed(isGet ? loadDelay : saveDelay);

    // The data is local, but the app should behave like a real client: no
    // internet means no answer. This makes the error state reachable by
    // switching on airplane mode.
    if (!await _isOnline()) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'No internet connection',
      );
    }

    final failOnce = isGet
        ? _debug.consumeLoadFailure()
        : _debug.consumeSaveFailure();
    if (failOnce) return _json({'message': 'Debug failure'}, 500);

    final path = options.uri.path;

    if (isGet && path == '/notices') {
      final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
      return _json(await _server.getNotices(unreadOnly: unreadOnly));
    }

    if (options.method == 'POST') {
      if (path == '/notices/read-all') return _json(await _server.readAll());

      final match = _readPath.firstMatch(path);
      if (match != null) {
        final body = await _server.setRead(
          match.group(1)!,
          isRead: match.group(2) == 'read',
        );
        return body == null
            ? _json({'message': 'Notice not found'}, 404)
            : _json(body);
      }
    }

    return _json({'message': 'Not found'}, 404);
  }

  ResponseBody _json(Map<String, dynamic> body, [int status = 200]) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  static Future<bool> _hasInternet() async {
    if (kIsWeb) return true;
    try {
      final result = await InternetAddress.lookup(
        'example.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on Object {
      return false;
    }
  }

  @override
  void close({bool force = false}) {}
}
