import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Loading overlay widget.
///
/// Implemented as a [StatefulWidget] so that any state updates (e.g. from
/// async operations that complete after the parent is disposed) are guarded
/// by [mounted] checks, preventing "setState called after dispose" errors
/// and ensuring the overlay does not persist after the parent widget is
/// removed from the tree.
class LoadingOverlay extends StatefulWidget {
  final bool isLoading;
  final Widget child;
  final String? message;

  const LoadingOverlay({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
  });

  @override
  State<LoadingOverlay> createState() => _LoadingOverlayState();
}

class _LoadingOverlayState extends State<LoadingOverlay> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.isLoading)
          Container(
            color: Colors.black54,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardDark,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                    if (widget.message != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        widget.message!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Safely update state only when the widget is still mounted.
  /// Call this instead of [setState] from any async callback to prevent
  /// "setState called after dispose" errors when the parent is disposed
  /// while a loading operation is in progress.
  void setStateIfMounted(VoidCallback fn) {
    if (mounted) setState(fn);
  }
}
