import 'package:flutter/material.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

/// Live viewer list with VIP badges and entry animations
class LiveViewerList extends StatelessWidget {
  final List<UserModel> viewers;
  final int totalViewers;
  final VoidCallback onTap;

  const LiveViewerList({
    super.key,
    required this.viewers,
    required this.totalViewers,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Viewer avatars (max 3)
            SizedBox(
              width: viewers.length > 3 ? 60 : viewers.length * 20.0,
              height: 24,
              child: Stack(
                children: List.generate(
                  viewers.length > 3 ? 3 : viewers.length,
                  (index) => Positioned(
                    left: index * 16.0,
                    child: UserAvatar(
                      url: viewers[index].avatar,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Viewer count
            Text(
              totalViewers > 999
                  ? '${(totalViewers / 1000).toStringAsFixed(1)}K'
                  : totalViewers.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.remove_red_eye_rounded,
              color: Colors.white70,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}

