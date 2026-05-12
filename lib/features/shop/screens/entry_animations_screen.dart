import 'package:flutter/material.dart';
import 'package:sashlive/core/theme/app_colors.dart';

class EntryAnimationsScreen extends StatelessWidget {
  const EntryAnimationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Entry Animations')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 8,
        itemBuilder: (context, index) => Container(
          decoration: BoxDecoration(
            gradient: index % 2 == 0 ? AppColors.primaryGradient : AppColors.pkGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.animation_rounded, color: AppColors.white, size: 40),
              const SizedBox(height: 8),
              Text('Animation $index', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 14),
                  Text('${(index + 1) * 200}', style: const TextStyle(color: AppColors.coinGold, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

