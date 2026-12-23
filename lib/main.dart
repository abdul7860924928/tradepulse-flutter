import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/bindings/app_binding.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/theme/app_theme.dart';
import 'services/auth_storage_service.dart';
import 'services/mock_market_feed_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Transparent edge-to-edge status bar complementing the emerald gradient headers.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // Initialize persistent core services before mounting GetMaterialApp.
  await Get.putAsync<StorageService>(
    () => StorageService().init(),
    permanent: true,
  );
  await Get.putAsync<AuthStorageService>(
    () => AuthStorageService().init(),
    permanent: true,
  );
  Get.put<MockMarketFeedService>(MockMarketFeedService(), permanent: true);

  runApp(const TradePulseApp());
}

class TradePulseApp extends StatelessWidget {
  const TradePulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TradePulse',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialBinding: AppBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}
