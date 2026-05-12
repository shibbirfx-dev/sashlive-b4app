import 'package:get/get.dart';
import '../controllers/talents_controller.dart';

class TalentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TalentsController>(() => TalentsController());
  }
}
