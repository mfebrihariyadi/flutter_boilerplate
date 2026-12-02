import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:toastification/toastification.dart';

import 'core/bindings/app_binding.dart';
import 'core/bindings/base_binding.dart';
import 'core/components/base_field/abstract_base_dropdown.dart';
import 'core/constants/app_constant.dart';
import 'core/helpers/formatdate_helper.dart';
import 'core/logger/app_logger.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.i('Starting application bootstrap', tag: 'Bootstrap');
  await FormatDateHelper.init();
  await AppBinding.init();
  AppLogger.i('Application services initialized', tag: 'Bootstrap');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: GetMaterialApp(
        title: AppConstant.appName,
        debugShowCheckedModeBanner: false,
        // Localization (tanggal & widget Material berbahasa Indonesia)
        localizationsDelegates: [
          ...GlobalMaterialLocalizations.delegates,
          // Widget material_ui (dropdown_search) memakai localizations sendiri.
          ...BaseDropdownField.localizationsDelegates,
        ],
        supportedLocales: const [Locale('id'), Locale('en')],
        locale: const Locale('id'),
        fallbackLocale: const Locale('en'),
        // Theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        // Routes
        initialBinding: BaseBinding(),
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
        // Default Transitions
        defaultTransition: Transition.cupertino,
        builder: (context, child) {
          child = NotificationListener<OverscrollIndicatorNotification>(
            onNotification: (OverscrollIndicatorNotification? overscroll) {
              overscroll!.disallowIndicator();
              return true;
            },
            child: child!,
          );

          return child;
        },
      ),
    );
  }
}
