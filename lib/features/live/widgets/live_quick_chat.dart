import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// Quick chat phrases panel for live rooms
class LiveQuickChat extends StatelessWidget {
  final Function(String) onPhraseTap;

  const LiveQuickChat({
    super.key,
    required this.onPhraseTap,
  });

  static const List<String> phrases = [
    '?? Hello!',
    '?? Love it!',
    '?? Amazing!',
    '?? LOL',
    '?? Awesome!',
    '?? Perfect!',
    '?? Congrats!',
    '?? Beautiful!',
    '?? Strong!',
    '? Star!',
    '?? Nice song!',
    '?? Good job!',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Chat',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.builder(
              scrollDirection: Axis.horizontal,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.4,
              ),
              itemCount: phrases.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => onPhraseTap(phrases[index]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.3),
                          AppColors.secondary.withValues(alpha: 0.3),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
                    ),
                    child: Center(
                      child: Text(
                        phrases[index],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


