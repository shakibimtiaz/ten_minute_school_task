import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ten_minute_school_task/core/localization/app_locales.dart';
import 'package:ten_minute_school_task/core/style.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice_failure.dart';
import 'package:ten_minute_school_task/features/notice/domain/notice_repository.dart';
import 'package:ten_minute_school_task/features/notice/presentation/screens/notice_view.dart';

class _Repo implements NoticeRepository {
  _Repo(this.notices);

  final List<Notice> notices;
  bool failSaves = false;
  bool failLoad = false;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    if (failLoad) throw const NoticeNetworkFailure();
    return NoticeFeed(serverTime: DateTime(2026, 1, 2, 12), notices: notices);
  }

  @override
  Future<void> markRead(String id) async {
    if (failSaves) throw const NoticeServerFailure();
  }

  @override
  Future<void> markUnread(String id) async {}

  @override
  Future<int> markAllRead() async => 0;
}

Notice _notice(String id, String title, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.exams,
  titleEn: title,
  titleBn: title,
  bodyEn: 'Full text of $title',
  bodyBn: 'Full text of $title',
  publishedAt: DateTime(2026, 1, 2, 10),
  isRead: isRead,
);

Future<void> _pump(WidgetTester tester, _Repo repo) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.path,
      fallbackLocale: AppLocales.en,
      startLocale: AppLocales.en,
      child: ProviderScope(
        retry: (_, _) => null,
        overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
        child: Builder(
          builder: (context) => MaterialApp(
            theme: ThemeData(extensions: const [AppStyle.light]),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: const NoticeView(),
          ),
        ),
      ),
    ),
  );
  // Let easy_localization load the JSON from the asset bundle.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  // Asset futures cached in one test never finish in the next test's
  // fake-async zone, so start each test with an empty asset cache.
  setUp(rootBundle.clear);

  testWidgets('opening a notice expands it and counts the badge down', (
    tester,
  ) async {
    await _pump(
      tester,
      _Repo([
        _notice('a', 'Exam routine'),
        _notice('b', 'Holiday', isRead: true),
      ]),
    );

    expect(find.text('Exam routine'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('1'), findsOneWidget); // unread badge
    expect(find.text('Full text of Exam routine'), findsNothing);

    await tester.tap(find.text('Exam routine'));
    await tester.pumpAndSettle();

    expect(find.text('Full text of Exam routine'), findsOneWidget);
    expect(find.text('New'), findsNothing);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('a failed save rolls back and offers Retry', (tester) async {
    final repo = _Repo([_notice('a', 'Exam routine')])..failSaves = true;
    await _pump(tester, repo);

    await tester.tap(find.text('Exam routine'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('unread filter shows the caught-up view', (tester) async {
    await _pump(tester, _Repo([_notice('a', 'Holiday', isRead: true)]));

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('empty state', (tester) async {
    await _pump(tester, _Repo([]));
    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('error state offers Retry', (tester) async {
    await _pump(tester, _Repo([])..failLoad = true);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
