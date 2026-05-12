import 'package:get/get.dart';
import '../controllers/wallet_controller.dart';

class WalletBinding extends Bindings {
  @override
  void dependencies() {
    // WalletController is already registered as permanent in InitialBinding.
    // Only register if somehow not present.
    if (!Get.isRegistered<WalletController>()) {
      Get.lazyPut<WalletController>(() => WalletController());
    }
  }
}
