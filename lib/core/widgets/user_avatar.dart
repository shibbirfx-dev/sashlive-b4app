import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String url;
  final double size;
  final bool isOnline;
  final String? frameId;
  final bool isLive;

  const UserAvatar({
    super.key,
    required this.url,
    this.size = 40,
    this.isOnline = false,
    this.frameId,
    this.isLive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'User profile picture',
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: url.isEmpty ? AppColors.primaryGradient : null,
              color: url.isEmpty ? null : AppColors.surface,
            ),
            child: ClipOval(
              child: url.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      width: size,
                      height: size,
                      memCacheWidth: 120,
                      memCacheHeight: 120,
                      placeholder: (context, url) =>
                          Container(color: AppColors.surface),
                      errorWidget: (context, url, error) => Image.asset(
                        'assets/images/placeholder_avatar.png',
                        fit: BoxFit.cover,
                      ),
                    )
                  : Icon(Icons.person_rounded,
                      color: AppColors.white, size: size * 0.5,),
            ),
          ),
          if (isOnline)
            Positioned(
              bottom: 0,
              right: 0,
              child: Semantics(
                label: 'Online status',
                child: Container(
                  width: size * 0.28,
                  height: size * 0.28,
                  decoration: BoxDecoration(
                    color: AppColors.online,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.background, width: 1.5),
                  ),
                ),
              ),
            ),
          if (isLive)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Semantics(
                label: 'Currently live',
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 1),
                  decoration: const BoxDecoration(
                    gradient: AppColors.liveGradient,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(100)),
                  ),
                  child: const Text('LIVE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppColors.white,
                          fontSize: 7,
                          fontWeight: FontWeight.w800,),),
                ),
              ),
            ),
          if (frameId != null)
            // Decorative avatar frame overlay — excluded from semantics
            // because the frame is purely visual and the avatar image
            // already has a 'User profile picture' label.
            ExcludeSemantics(
              child: Positioned.fill(
                child: Image.asset(
                  'assets/images/avatar_frame.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
