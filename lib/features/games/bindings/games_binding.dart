import 'package:get/get.dart';
import 'package:sashlive/core/services/game_multiplayer_service.dart';
import '../controllers/games_controller.dart';

class GamesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GamesController>(() => GamesController());

    // GameMultiplayerService is needed by GameLeaderboardScreen for
    // real-time Firestore streams. Register as a permanent service so it
    // survives navigation and is available across all game screens.
    if (!Get.isRegistered<GameMultiplayerService>()) {
      Get.put<GameMultiplayerService>(
        GameMultiplayerService(),
        permanent: true,
      );
    }
  }
}
