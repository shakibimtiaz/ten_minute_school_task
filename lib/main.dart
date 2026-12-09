import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/localization/app_locales.dart';
import 'core/storage/shared_preferences_provider.dart';
import 'features/notice/data/notice_data_providers.dart';
import 'features/notice/domain/notice_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: AppLocales.supported,
      path: AppLocales.path,
      fallbackLocale: AppLocales.en,
      startLocale: AppLocales.en,
      child: ProviderScope(
        // Riverpod 3 retries failed providers by default. Turn that off so a
        // failed load shows the error state, and Retry stays the user's call.
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          // Composition root: bind the domain contract to the data layer.
          noticeRepositoryProvider.overrideWith(
            (ref) => ref.watch(noticeRepositoryImplProvider),
          ),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}
