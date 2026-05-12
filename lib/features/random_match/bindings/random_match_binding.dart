import 'package:get/get.dart';
import '../controllers/random_match_controller.dart';

class RandomMatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RandomMatchController>(() => RandomMatchController());
  }
}
