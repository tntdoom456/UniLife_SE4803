import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/bindings/main_binding.dart';
import 'core/network/api_client.dart';
import 'core/network/token_storage.dart';
import 'core/route/app_pages.dart';
import 'core/route/app_routes.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = Get.put<TokenStorage>(TokenStorage(), permanent: true);
  Get.put<ApiClient>(ApiClient(tokenStorage), permanent: true);

  final loggedIn = await tokenStorage.hasToken();
  runApp(UniLifeApp(initialRoute: loggedIn ? Routes.HOME : Routes.LOGIN));
}

class UniLifeApp extends StatelessWidget {
  final String initialRoute;

  const UniLifeApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'UniLife',
      theme: AppTheme.darkTheme,
      initialRoute: initialRoute,
      getPages: AppPages.routes,
      initialBinding: MainBinding(),
      debugShowCheckedModeBanner: false,
    );
  }
}