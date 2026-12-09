import 'dart:convert';

import 'package:flutter/services.dart';

/// A fake back end that lives in memory. It seeds itself from
/// `assets/mock/notices.json` and keeps the read flags in memory, so after a
/// successful save the next `GET` returns the new state.
class NoticeMockServer {
  NoticeMockServer({required AssetBundle bundle, DateTime Function()? clock})
    : _bundle = bundle,
      _clock = clock ?? DateTime.now;

  static const seedAsset = 'assets/mock/notices.json';

  final AssetBundle _bundle;
  final DateTime Function() _clock;

  /// All notices, newest first. Null until the seed is loaded.
  List<Map<String, dynamic>>? _notices;

  Future<List<Map<String, dynamic>>> _load() async {
    final cached = _notices;
    if (cached != null) return cached;

    final raw = await _bundle.loadString(seedAsset);
    final seed = (jsonDecode(raw) as Map<String, dynamic>)['notices'] as List;
    final now = _clock();
    final notices =
        [
          for (final item in seed.cast<Map<String, dynamic>>())
            _withTimestamp(item, now),
        ]..sort(
          (a, b) => (b['published_at'] as String).compareTo(
            a['published_at'] as String,
          ),
        );
    return _notices = notices;
  }

  /// The seed only has a time of day plus `days_ago`, so the mock data never
  /// goes stale. Turn it into a full ISO-8601 timestamp.
  Map<String, dynamic> _withTimestamp(Map<String, dynamic> item, DateTime now) {
    final parts = (item['published_at'] as String).split(':').map(int.parse);
    final [hour, minute, second] = parts.toList();
    final daysAgo = (item['days_ago'] as int?) ?? 0;
    var publishedAt = DateTime(
      now.year,
      now.month,
      now.day - daysAgo,
      hour,
      minute,
      second,
    );
    // A time later today has not happened yet: move it back one day.
    if (publishedAt.isAfter(now)) {
      publishedAt = publishedAt.subtract(const Duration(days: 1));
    }
    return {
      for (final entry in item.entries)
        if (entry.key != 'days_ago') entry.key: entry.value,
      'published_at': publishedAt.toIso8601String(),
    };
  }

  /// `GET /notices` and `GET /notices?filter=unread`.
  Future<Map<String, dynamic>> getNotices({bool unreadOnly = false}) async {
    final all = await _load();
    final notices = [
      for (final notice in all)
        if (!unreadOnly || notice['is_read'] != true) {...notice},
    ];
    return {
      'server_time': _clock().toIso8601String(),
      // Empty-state demo: comment out the next line and hot restart.
      'notices': notices,
    };
  }

  /// `POST /notices/{id}/read`. Returns null when the id is unknown.
  Future<Map<String, dynamic>?> setRead(
    String id, {
    required bool isRead,
  }) async {
    final all = await _load();
    for (final notice in all) {
      if (notice['id'] == id) {
        notice['is_read'] = isRead;
        return {'id': id, 'is_read': isRead};
      }
    }
    return null;
  }

  /// `POST /notices/read-all`.
  Future<Map<String, dynamic>> readAll() async {
    final all = await _load();
    var updated = 0;
    for (final notice in all) {
      if (notice['is_read'] != true) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return {'updated': updated};
  }
}
