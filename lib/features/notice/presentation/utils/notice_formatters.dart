import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../domain/notice.dart';

const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

/// Shows numbers in Bangla digits when the app is in Bangla.
String localizedNumber(BuildContext context, int value) {
  final text = '$value';
  if (context.locale.languageCode != 'bn') return text;
  return text.replaceAllMapped(
    RegExp(r'\d'),
    (match) => _bnDigits[int.parse(match[0]!)],
  );
}

/// "Just now", "12 min ago", "2 h ago", "Yesterday", "Mon", then "3 Dec".
/// [now] is the server time from the last fetch, so the device clock
/// cannot skew it.
String relativeTime(BuildContext context, DateTime time, DateTime now) {
  final locale = context.locale.toLanguageTag();
  final diff = now.difference(time);
  final today = DateUtils.dateOnly(now);
  final day = DateUtils.dateOnly(time);
  final daysAgo = today.difference(day).inDays;

  if (diff.inMinutes < 1) return tr('time.just_now');
  if (diff.inHours < 1) {
    return tr(
      'time.minutes_ago',
      args: [localizedNumber(context, diff.inMinutes)],
    );
  }
  if (daysAgo == 0) {
    return tr('time.hours_ago', args: [localizedNumber(context, diff.inHours)]);
  }
  if (daysAgo == 1) return tr('time.yesterday');
  if (daysAgo < 7) return DateFormat.E(locale).format(time);
  return DateFormat.MMMd(locale).format(time);
}

String categoryLabel(NoticeCategory category) => tr('filter.${category.name}');
