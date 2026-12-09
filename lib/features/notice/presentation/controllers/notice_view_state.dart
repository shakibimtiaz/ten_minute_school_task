import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/notice.dart';
import 'notices_controller.dart';

part 'notice_view_state.g.dart';

enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  String get labelKey => 'filter.$name';

  bool matches(Notice notice) => switch (this) {
    NoticeFilter.all => true,
    NoticeFilter.unread => !notice.isRead,
    NoticeFilter.exams => notice.category == NoticeCategory.exams,
    NoticeFilter.classes => notice.category == NoticeCategory.classes,
    NoticeFilter.general => notice.category == NoticeCategory.general,
  };
}

@riverpod
class SelectedFilter extends _$SelectedFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

/// The id of the notice that is open in place, if any. Only one is open at a
/// time, which keeps the list easy to scan.
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;

  void toggle(String id) => state = state == id ? null : id;

  void collapse(String id) {
    if (state == id) state = null;
  }
}

@riverpod
int unreadCount(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value?.notices;
  return notices?.where((notice) => !notice.isRead).length ?? 0;
}

/// The list after the selected filter. In the Unread filter, the notice that
/// is open stays visible after it is marked read, so it does not vanish
/// from under the reader's finger.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value?.notices;
  if (notices == null) return const [];
  final filter = ref.watch(selectedFilterProvider);
  final expandedId = ref.watch(expandedNoticeProvider);
  return [
    for (final notice in notices)
      if (filter.matches(notice) ||
          (filter == NoticeFilter.unread && notice.id == expandedId))
        notice,
  ];
}
