import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LiveCommentItem extends StatelessWidget {
  final Map<String, dynamic> comment;
  const LiveCommentItem({super.key, required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: AppColors.primary,
            backgroundImage: (comment['userAvatar'] as String?)?.isNotEmpty == true
                ? NetworkImage(comment['userAvatar'] as String)
                : null,
            child: (comment['userAvatar'] as String?)?.isEmpty == true
                ? const Icon(Icons.person_rounded, color: AppColors.white, size: 12)
                : null,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.black45,
                borderRadius: BorderRadius.circular(12),
              ),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '${comment['userName'] ?? ''} ',
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                    TextSpan(
                      text: (comment['text'] as String?) ?? '',
                      style: const TextStyle(color: AppColors.white, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
