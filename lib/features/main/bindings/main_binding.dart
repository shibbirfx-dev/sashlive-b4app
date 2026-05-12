import 'package:get/get.dart';
import 'package:sashlive/features/chat/controllers/chat_controller.dart';
import 'package:sashlive/features/feed/controllers/feed_controller.dart';
import 'package:sashlive/features/live/controllers/live_controller.dart';
import 'package:sashlive/features/live/controllers/party_room_controller.dart';
import 'package:sashlive/features/main/controllers/main_controller.dart';
import 'package:sashlive/features/notifications/controllers/notification_controller.dart';
import 'package:sashlive/features/profile/controllers/profile_controller.dart';
import 'package:sashlive/features/wallet/controllers/wallet_controller.dart';

class MainBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController());
    Get.lazyPut<LiveController>(() => LiveController());
    Get.lazyPut<PartyRoomController>(() => PartyRoomController());
    Get.lazyPut<FeedController>(() => FeedController());
    Get.lazyPut<ChatController>(() => ChatController());
    Get.lazyPut<ProfileController>(() => ProfileController());

    // permanent in InitialBinding — only register if somehow not present.
    if (!Get.isRegistered<WalletController>()) {
      Get.lazyPut<WalletController>(() => WalletController());
    }
    if (!Get.isRegistered<NotificationController>()) {
      Get.lazyPut<NotificationController>(() => NotificationController());
    }
  }
}
