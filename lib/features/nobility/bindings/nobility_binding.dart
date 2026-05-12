import 'package:get/get.dart';
import '../controllers/nobility_controller.dart';

class NobilityBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NobilityController>(() => NobilityController());
  }
}
