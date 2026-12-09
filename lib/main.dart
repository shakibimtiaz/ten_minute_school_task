import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ten_minute_school_task/route/approute.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Ten Minute School',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: Approute.getNoticeScreen(),
      getPages: Approute.routes,
    );
  }
}
