import 'package:get/get.dart';
import '../controllers/moments_controller.dart';
import '../controllers/story_highlights_controller.dart';

class MomentsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MomentsController>(() => MomentsController());
    Get.lazyPut<StoryHighlightsController>(() => StoryHighlightsController());
  }
}
