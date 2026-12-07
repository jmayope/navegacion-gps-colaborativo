import 'package:get/get.dart';

import '../controllers/new_alert_controller.dart';

class NewAlertBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NewAlertController>(
      () => NewAlertController(),
    );
  }
}
