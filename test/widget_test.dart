import 'package:flutter_test/flutter_test.dart';

import 'package:ten_minute_school_task/features/notice/view/notice_view.dart';
import 'package:ten_minute_school_task/main.dart';

void main() {
  testWidgets('App starts on NoticeView', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(NoticeView), findsOneWidget);
  });
}
