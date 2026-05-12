import 'package:get/get.dart';
import 'package:sashlive/features/live/controllers/live_controller.dart';
import 'package:sashlive/features/live/controllers/party_room_controller.dart';

class LiveBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LiveController>(() => LiveController());
    Get.lazyPut<PartyRoomController>(() => PartyRoomController());
  }
}
