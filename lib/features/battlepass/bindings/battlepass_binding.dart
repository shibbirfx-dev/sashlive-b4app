import 'package:get/get.dart';
import '../controllers/battlepass_controller.dart';

class BattlePassBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<BattlePassController>(() => BattlePassController());
  }
}
