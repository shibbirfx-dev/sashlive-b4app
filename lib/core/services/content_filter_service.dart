import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// AI Content Filter Service
/// Supports text and image moderation via Cloud Code for enhanced security.
class ContentFilterService extends GetxService {
  
  /// Check text for inappropriate content via Parse Cloud Code
  /// Returns true if content is SAFE to post
  Future<bool> checkText(String text) async {
    try {
      if (text.trim().isEmpty) return true;

      debugPrint('[ContentFilter] Checking text via Cloud Code...');

      final response = await ParseCloudFunction('moderateContent')
          .execute(parameters: {'text': text});

      if (response.success && response.result != null) {
        final bool isSafe = response.result['isSafe'] ?? true;
        
        if (!isSafe) {
          debugPrint('[ContentFilter] Text FLAGGED by server moderation');
        }
        return isSafe;
      }

      // Fail open — allow content if server call fails
      return true;
    } catch (e) {
      debugPrint('[ContentFilter] Text check error: $e');
      return true; // Fail open
    }
  }

  /// Check image for inappropriate content via Parse Cloud Code
  /// Returns true if image is SAFE to post
  Future<bool> checkImage(String imageUrl) async {
    try {
      debugPrint('[ContentFilter] Checking image via Cloud Code: $imageUrl');

      final response = await ParseCloudFunction('moderateContent')
          .execute(parameters: {'imageUrl': imageUrl});

      if (response.success && response.result != null) {
        final bool isSafe = response.result['isSafe'] ?? true;
        
        if (!isSafe) {
          debugPrint('[ContentFilter] Image FLAGGED by server moderation');
        }
        return isSafe;
      }

      return true; // Fail open
    } catch (e) {
      debugPrint('[ContentFilter] Image check error: $e');
      return true; // Fail open
    }
  }

  /// Check both text and image
  Future<Map<String, bool>> checkContent({
    String? text,
    String? imageUrl,
  }) async {
    final results = <String, bool>{};

    if (text != null && imageUrl != null) {
       // Single call for both
       final response = await ParseCloudFunction('moderateContent')
          .execute(parameters: {'text': text, 'imageUrl': imageUrl});
       
       if (response.success && response.result != null) {
         results['text'] = response.result['isSafe'] ?? true;
         results['image'] = response.result['isSafe'] ?? true;
         return results;
       }
    }

    if (text != null) {
      results['text'] = await checkText(text);
    }

    if (imageUrl != null) {
      results['image'] = await checkImage(imageUrl);
    }

    return results;
  }
}

