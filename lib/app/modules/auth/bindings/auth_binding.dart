import 'package:get/get.dart';

import '../../../../core/services/session_service.dart';
import '../controllers/auth_controller.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => AuthController(Get.find(), Get.find(), Get.find<SessionService>()),
    );
  }
}
