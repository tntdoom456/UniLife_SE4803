import 'package:get/get.dart';

import '../../../../core/network/api_client.dart';
import '../../../../core/network/token_storage.dart';
import '../../../../core/route/app_routes.dart';
import '../../../home/presentation/controllers/home_controller.dart';
import '../../../schedule/presentation/controllers/schedule_controller.dart';
import '../../../wellness/presentation/controllers/wellness_controller.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/auth_repository.dart';
import '../../../materials/presentation/controllers/materials_controller.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = Get.find<AuthRepository>();
  final TokenStorage _tokenStorage = Get.find<TokenStorage>();
  final ApiClient _apiClient = Get.find<ApiClient>();

  final isLoading = false.obs;
  final currentUser = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    _apiClient.onUnauthorized = _handleUnauthorized;
  }

  Future<void> _clearFeatureControllers() async {
    if (Get.isRegistered<ScheduleController>()) {
      await Get.find<ScheduleController>().clearLocalState();
    }
    if (Get.isRegistered<MaterialsController>()) {
      await Get.find<MaterialsController>().clearLocalState();
    }
    if (Get.isRegistered<WellnessController>()) {
      await Get.find<WellnessController>().clearLocalState();
    }
  }

  Future<void> checkSessionAndRedirect() async {
    final hasToken = await _tokenStorage.hasToken();
    if (!hasToken) {
      Get.offAllNamed(Routes.LOGIN);
      return;
    }

    try {
      currentUser.value = await _authRepository.getProfile();
      Get.offAllNamed(Routes.HOME);
    } catch (_) {
      final stillHasToken = await _tokenStorage.hasToken();
      if (Get.currentRoute == Routes.SPLASH) {
        Get.offAllNamed(stillHasToken ? Routes.HOME : Routes.LOGIN);
      }
    }
  }

  Future<void> login({required String email, required String password}) async {
    isLoading.value = true;
    try {
      final result = await _authRepository.login(
        email: email,
        password: password,
      );
      await _tokenStorage.saveToken(result.accessToken);
      currentUser.value = result.user;

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().changePage(0);
      }
      // HomeBinding akan otomatis membuat & memuat ulang Schedule, Materials, dan Wellness
      Get.offAllNamed(Routes.HOME);
    } catch (e) {
      Get.snackbar(
        'Login Gagal',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    String? nim,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final result = await _authRepository.register(
        name: name,
        email: email,
        nim: nim,
        password: password,
      );
      await _tokenStorage.saveToken(result.accessToken);
      currentUser.value = result.user;

      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().changePage(0);
      }
      Get.offAllNamed(Routes.HOME);
      Get.snackbar(
        'Selamat Datang',
        'Akun ${result.user.name} berhasil dibuat.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Registrasi Gagal',
        ApiClient.extractErrorMessage(e),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _tokenStorage.deleteToken();
    currentUser.value = null;
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().changePage(0);
    }
    await _clearFeatureControllers();
    Get.offAllNamed(Routes.LOGIN);
  }

  void _handleUnauthorized() {
    currentUser.value = null;
    _clearFeatureControllers();
    if (Get.currentRoute != Routes.LOGIN) {
      Get.offAllNamed(Routes.LOGIN);
      Get.snackbar(
        'Sesi Berakhir',
        'Silakan login kembali untuk melanjutkan.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
