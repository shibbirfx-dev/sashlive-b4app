import 'package:get/get.dart';

class MainController extends GetxController {
  final RxInt currentIndex = 0.obs;
  final RxInt notificationBadgeCount = 0.obs;
  final RxBool showFab = true.obs;

  void changeTab(int index) {
    currentIndex.value = index;
    // Hide FAB on certain tabs if needed
    showFab.value = index != 4; // Hide on Me/Profile tab
  }

  void incrementNotificationBadge() {
    notificationBadgeCount.value++;
  }

  void clearNotificationBadge() {
    notificationBadgeCount.value = 0;
  }

  void setNotificationBadge(int count) {
    notificationBadgeCount.value = count;
  }
}
