import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;

  /// Fixed height override. When null, the button sizes itself via [verticalPadding].
  final double? height;
  final LinearGradient? gradient;
  final Color? color;

  /// Vertical padding used when [height] is null. Defaults to 14 dp.
  final double verticalPadding;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.width,
    // Keep backward-compatible default: null means use padding-based sizing.
    this.height,
    this.gradient,
    this.color,
    this.verticalPadding = 14,
  });

  double get _borderRadius => height != null ? height! / 2 : 28;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      gradient:
          onPressed == null ? null : (gradient ?? (color == null ? AppColors.primaryGradient : null)),
      color: onPressed == null ? AppColors.border : color,
      borderRadius: BorderRadius.circular(_borderRadius),
      boxShadow: onPressed != null
          ? [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.4),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );

    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.transparent,
      shadowColor: Colors.transparent,
      padding: height == null
          ? EdgeInsets.symmetric(vertical: verticalPadding, horizontal: 24)
          : EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_borderRadius),),
    );

    final child = isLoading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                color: AppColors.white, strokeWidth: 2,),
          )
        : Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.white,
            ),
          );

    if (height != null) {
      return Container(
        width: width ?? double.infinity,
        height: height,
        decoration: decoration,
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: buttonStyle,
          child: child,
        ),
      );
    }

    return Container(
      width: width ?? double.infinity,
      decoration: decoration,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: child,
      ),
    );
  }
}
