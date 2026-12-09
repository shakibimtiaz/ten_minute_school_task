import 'package:go_router/go_router.dart';

import '../features/notice/presentation/screens/notice_view.dart';

class AppRoute {
  const AppRoute._();

  static const String noticeScreen = '/';

  static final GoRouter router = GoRouter(
    initialLocation: noticeScreen,
    routes: [
      GoRoute(
        path: noticeScreen,
        name: 'notices',
        builder: (context, state) => const NoticeView(),
      ),
    ],
  );
}
