import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:ten_minute_school_task/features/notice/view/notice_view.dart';

class Approute {
  static const String noticeScreen = '/noticeScreen';

  static String getNoticeScreen() => noticeScreen;

  static final List<GetPage> routes = [
    GetPage(name: noticeScreen, page: () => NoticeView()),
  ]; 
}