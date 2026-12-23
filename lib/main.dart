import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/bindings/main_binding.dart';
import 'core/network/api_client.dart';
import 'core/network/token_storage.dart';
import 'core/route/app_pages.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = Get.put<TokenStorage>(TokenStorage(), permanent: true);
  Get.put<ApiClient>(ApiClient(tokenStorage), permanent: true);

  runApp(const UniLifeApp());
}

class UniLifeApp extends StatelessWidget {
  const UniLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'UniLife',
      theme: AppTheme.darkTheme,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
      initialBinding: MainBinding(),
      debugShowCheckedModeBanner: false,
    );
  }
}