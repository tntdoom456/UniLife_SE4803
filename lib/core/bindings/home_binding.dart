import 'package:get/get.dart';

import '../../features/materials/presentation/controllers/materials_controller.dart';
import '../../features/schedule/presentation/controllers/schedule_controller.dart';
import '../../features/wellness/presentation/controllers/wellness_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ScheduleController>(ScheduleController());
    Get.put<MaterialsController>(MaterialsController());
    Get.put<WellnessController>(WellnessController());
  }
}