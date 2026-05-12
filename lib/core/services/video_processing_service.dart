import 'dart:io';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import '../mock/mock_service.dart';

/// Video Processing Service
/// Uses ffmpeg_kit_flutter_min_gpl for video compression, trimming, and
/// thumbnail generation. Used by VLOG creation and reels upload features.
class VideoProcessingService extends GetxService {
  static const int _maxVideoSizeMB = 100;
  static const int _thumbnailWidth = 480;
  static const int _thumbnailHeight = 854;

  Future<VideoProcessResult> compressVideo({
    required String inputPath,
    int quality = 23,
    int bitrate = 2000000,
  }) async {
    if (MockService.enabled) {
      await Future.delayed(const Duration(seconds: 2));
      return VideoProcessResult(
        success: true,
        outputPath: inputPath,
        originalSize: 50000000,
        compressedSize: 15000000,
      );
    }

    try {
      Get.log('[VideoProcessing] Compressing video: $inputPath');

      final outputPath = _replaceExtension(inputPath, '_compressed.mp4');
      final bitrateK = bitrate ~/ 1000;

      // H.264 + AAC compression with fast preset for mobile
      final session = await FFmpegKit.execute(
        '-i "$inputPath" '
        '-c:v libx264 -crf $quality -b:v ${bitrateK}k '
        '-preset fast -movflags +faststart '
        '-c:a aac -b:a 128k '
        '-y "$outputPath"',
      );

      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        final originalFile = File(inputPath);
        final outputFile = File(outputPath);
        return VideoProcessResult(
          success: true,
          outputPath: outputPath,
          originalSize: await originalFile.length(),
          compressedSize:
              outputFile.existsSync() ? outputFile.lengthSync() : 0,
        );
      } else {
        final logs = await session.getAllLogsAsString();
        Get.log('[VideoProcessing] Compression failed: $logs');
        return VideoProcessResult(
          success: false,
          error: 'FFmpeg compression failed (rc: $returnCode)',
        );
      }
    } catch (e) {
      Get.log('[VideoProcessing] Compression error: $e');
      return VideoProcessResult(success: false, error: e.toString());
    }
  }

  Future<VideoProcessResult> trimVideo({
    required String inputPath,
    required Duration start,
    required Duration end,
  }) async {
    if (MockService.enabled) {
      await Future.delayed(const Duration(seconds: 2));
      return VideoProcessResult(success: true, outputPath: inputPath);
    }

    try {
      Get.log('[VideoProcessing] Trimming video: $inputPath');

      final outputPath = _replaceExtension(inputPath, '_trimmed.mp4');
      final startStr = _formatDuration(start);
      final durationStr = _formatDuration(end - start);

      // Stream copy for fast trimming (no re-encode)
      final session = await FFmpegKit.execute(
        '-i "$inputPath" '
        '-ss $startStr -t $durationStr '
        '-c copy -movflags +faststart '
        '-y "$outputPath"',
      );

      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        return VideoProcessResult(success: true, outputPath: outputPath);
      } else {
        final logs = await session.getAllLogsAsString();
        Get.log('[VideoProcessing] Trim failed: $logs');
        return VideoProcessResult(
          success: false,
          error: 'FFmpeg trim failed (rc: $returnCode)',
        );
      }
    } catch (e) {
      Get.log('[VideoProcessing] Trim error: $e');
      return VideoProcessResult(success: false, error: e.toString());
    }
  }

  Future<VideoProcessResult> generateThumbnail({
    required String videoPath,
    int width = _thumbnailWidth,
    int height = _thumbnailHeight,
    Duration? atPosition,
  }) async {
    if (MockService.enabled) {
      await Future.delayed(const Duration(milliseconds: 500));
      return VideoProcessResult(
        success: true,
        outputPath: _replaceExtension(videoPath, '_thumb.jpg'),
      );
    }

    try {
      Get.log('[VideoProcessing] Generating thumbnail: $videoPath');

      final outputPath = _replaceExtension(videoPath, '_thumb.jpg');
      final posSeconds =
          atPosition != null ? atPosition.inMilliseconds / 1000.0 : 1.0;

      // Extract single frame at the given position, scale to target size
      final session = await FFmpegKit.execute(
        '-i "$videoPath" '
        '-ss $posSeconds '
        '-vframes 1 '
        '-vf "scale=$width:$height:force_original_aspect_ratio=decrease,'
        'pad=$width:$height:(ow-iw)/2:(oh-ih)/2" '
        '-q:v 2 '
        '-y "$outputPath"',
      );

      final returnCode = await session.getReturnCode();

      if (ReturnCode.isSuccess(returnCode)) {
        return VideoProcessResult(success: true, outputPath: outputPath);
      } else {
        final logs = await session.getAllLogsAsString();
        Get.log('[VideoProcessing] Thumbnail failed: $logs');
        return VideoProcessResult(
          success: false,
          error: 'FFmpeg thumbnail failed (rc: $returnCode)',
        );
      }
    } catch (e) {
      Get.log('[VideoProcessing] Thumbnail error: $e');
      return VideoProcessResult(success: false, error: e.toString());
    }
  }

  Future<bool> validateVideo(String path) async {
    try {
      final file = File(path);
      if (!file.existsSync()) return false;

      final size = file.lengthSync();
      if (size > _maxVideoSizeMB * 1024 * 1024) {
        Get.log('[VideoProcessing] Video too large: ${size / 1024 / 1024}MB');
        return false;
      }

      return true;
    } catch (e) {
      Get.log('[VideoProcessing] Validate error: $e');
      return false;
    }
  }

  String _replaceExtension(String path, String newSuffix) {
    final dir = p.dirname(path);
    final name = p.basenameWithoutExtension(path);
    return p.join(dir, '$name$newSuffix');
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}

class VideoProcessResult {
  final bool success;
  final String? outputPath;
  final int? originalSize;
  final int? compressedSize;
  final String? error;

  VideoProcessResult({
    required this.success,
    this.outputPath,
    this.originalSize,
    this.compressedSize,
    this.error,
  });

  double get compressionRatio =>
      (originalSize != null && compressedSize != null && originalSize! > 0)
          ? compressedSize! / originalSize!
          : 0.0;

  String get formattedOriginalSize => _formatSize(originalSize ?? 0);
  String get formattedCompressedSize => _formatSize(compressedSize ?? 0);

  static String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
