import 'package:get/get.dart';
import '../../../core/services/moderation_service.dart';
import '../controllers/moderation_controller.dart';

class ModerationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ModerationService>(() => ModerationService());
    Get.lazyPut<ModerationController>(() => ModerationController());
  }
}
