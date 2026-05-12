import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class FramesScreen extends StatelessWidget {
  const FramesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Avatar Frames')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.85,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: 12,
        itemBuilder: (context, index) => _FrameItem(index: index),
      ),
    );
  }
}

class _FrameItem extends StatelessWidget {
  final int index;
  const _FrameItem({required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: index % 3 == 0
                  ? AppColors.primaryGradient
                  : index % 3 == 1
                      ? AppColors.goldGradient
                      : AppColors.pkGradient,
            ),
            child: const Icon(Icons.person_rounded,
                color: AppColors.white, size: 30,),
          ),
          const SizedBox(height: 6),
          Text('Frame $index',
              style: const TextStyle(color: AppColors.white, fontSize: 11),),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.monetization_on_rounded,
                  color: AppColors.coinGold, size: 12,),
              Text('${(index + 1) * 50}',
                  style:
                      const TextStyle(color: AppColors.coinGold, fontSize: 11),),
            ],
          ),
        ],
      ),
    );
  }
}

