import 'package:get/get.dart';

import '../network/api_client.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/home/presentation/controllers/home_controller.dart';
import '../../features/materials/presentation/controllers/materials_controller.dart';
import '../../features/schedule/data/repositories/schedule_repository.dart';
import '../../features/schedule/presentation/controllers/schedule_controller.dart';
import '../../features/wellness/data/repositories/wellness_repository.dart';
import '../../features/wellness/presentation/controllers/wellness_controller.dart';
import '../../features/materials/data/repositories/materials_repository.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthRepository>(
      AuthRepository(Get.find<ApiClient>()),
      permanent: true,
    );
    Get.put<ScheduleRepository>(
      ScheduleRepository(Get.find<ApiClient>()),
      permanent: true,
    );
    Get.put<WellnessRepository>(
      WellnessRepository(Get.find<ApiClient>()),
      permanent: true,
    );
    Get.put<MaterialsRepository>(
      MaterialsRepository(Get.find<ApiClient>()),
      permanent: true,
    );

    Get.put<HomeController>(HomeController(), permanent: true);
    Get.put<AuthController>(AuthController(), permanent: true);

    // Lazy + fenix: baru dibuat saat masuk HomePage, otomatis dibuat ulang setelah logout -> login
    Get.lazyPut<ScheduleController>(() => ScheduleController(), fenix: true);
    Get.lazyPut<MaterialsController>(() => MaterialsController(), fenix: true);
    Get.lazyPut<WellnessController>(() => WellnessController(), fenix: true);
  }
}
