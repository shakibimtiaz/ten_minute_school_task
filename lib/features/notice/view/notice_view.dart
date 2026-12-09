import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ten_minute_school_task/features/notice/controller/notice_controller.dart';

class NoticeView extends StatelessWidget {
   NoticeView({super.key});

  final NoticeController controller = Get.put(NoticeController()); 

  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
}