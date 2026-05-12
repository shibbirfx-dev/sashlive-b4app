import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/earnings_controller.dart';

class CreatorProgramScreen extends StatefulWidget {
  const CreatorProgramScreen({super.key});

  @override
  State<CreatorProgramScreen> createState() => _CreatorProgramScreenState();
}

class _CreatorProgramScreenState extends State<CreatorProgramScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final EarningsController controller = Get.find<EarningsController>();
  String _selectedTierId = 'rising';

  static const _tiers = [
    _ProgramTier(
      id: 'rising',
      name: 'Rising Creator',
      emoji: '🌱',
      color: Color(0xFF4CAF50),
      requirements: ['500+ followers', '5+ streams/month', 'No violations'],
      benefits: ['Creator badge on profile', 'Access to Creator Fund', 'Priority in search', '500 bonus coins/month'],
      monthlyBonus: 500,
    ),
    _ProgramTier(
      id: 'established',
      name: 'Established Creator',
      emoji: '⭐',
      color: Color(0xFF2575FC),
      requirements: ['5,000+ followers', '15+ streams/month', 'Verified account'],
      benefits: ['All Rising Creator benefits', 'Blue verified badge', 'Dedicated support agent', '2,000 bonus coins/month'],
      monthlyBonus: 2000,
    ),
    _ProgramTier(
      id: 'star',
      name: 'Star Creator',
      emoji: '🌟',
      color: Color(0xFFFF8C42),
      requirements: ['50,000+ followers', '20+ streams/month', 'Top 100 ranking'],
      benefits: ['All Established benefits', 'Gold star badge', 'Featured on homepage', '10,000 bonus coins/month'],
      monthlyBonus: 10000,
    ),
    _ProgramTier(
      id: 'elite',
      name: 'Elite Creator',
      emoji: '👑',
      color: Color(0xFFFFD700),
      requirements: ['500,000+ followers', 'Top 10 ranking', 'Agency partnership'],
      benefits: ['All Star benefits', 'Crown badge', 'Personal account manager', '50,000 bonus coins/month'],
      monthlyBonus: 50000,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _ProgramHeader(),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              tabs: const [Tab(text: 'Program Tiers'), Tab(text: 'My Status')],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _TiersTab(
              tiers: _tiers,
              selectedTierId: _selectedTierId,
              onSelect: (id) => setState(() => _selectedTierId = id),
            ),
            _MyStatusTab(currentTier: _tiers[0]),
          ],
        ),
      ),
    );
  }
}

class _ProgramHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF2D0B5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🎯', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Creator Program', style: TextStyle(color: AppColors.white, fontSize: 22, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                  Text('Level up your career at SashLive', style: TextStyle(color: AppColors.white.withValues(alpha: 0.7), fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              _HeaderStat(label: '4 Tiers', icon: Icons.layers_rounded, color: AppColors.primary),
              SizedBox(width: 12),
              _HeaderStat(label: 'Bonuses', icon: Icons.monetization_on_rounded, color: AppColors.coinGold),
              SizedBox(width: 12),
              _HeaderStat(label: 'Exclusive Perks', icon: Icons.star_rounded, color: AppColors.secondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  const _HeaderStat({required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _TiersTab extends StatelessWidget {
  final List<_ProgramTier> tiers;
  final String selectedTierId;
  final Function(String) onSelect;

  const _TiersTab({required this.tiers, required this.selectedTierId, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tiers.length,
      itemBuilder: (_, i) {
        final tier = tiers[i];
        final isSelected = selectedTierId == tier.id;
        return GestureDetector(
          onTap: () => onSelect(tier.id),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isSelected ? tier.color.withValues(alpha: 0.08) : AppColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? tier.color.withValues(alpha: 0.5) : AppColors.border, width: isSelected ? 2 : 1),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: tier.color.withValues(alpha: 0.1), borderRadius: const BorderRadius.vertical(top: Radius.circular(19))),
                  child: Row(
                    children: [
                      Text(tier.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(tier.name, style: TextStyle(color: tier.color, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
                            Text('+${tier.monthlyBonus} Coins Monthly', style: const TextStyle(color: AppColors.coinGold, fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      if (isSelected) Icon(Icons.check_circle_rounded, color: tier.color),
                    ],
                  ),
                ),
                if (isSelected)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('REQUIREMENTS', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: tier.requirements.map((r) => _Badge(text: r)).toList()),
                        const SizedBox(height: 20),
                        const Text('BENEFITS', style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1)),
                        const SizedBox(height: 12),
                        ...tier.benefits.map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [Icon(Icons.star_rounded, color: tier.color, size: 16), const SizedBox(width: 8), Text(b, style: const TextStyle(color: Colors.white, fontSize: 13))]),
                        )),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  const _Badge({required this.text});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.border)),
      child: Text(text, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
    );
  }
}

class _MyStatusTab extends GetView<EarningsController> {
  final _ProgramTier currentTier;
  const _MyStatusTab({required this.currentTier});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [currentTier.color.withValues(alpha: 0.2), currentTier.color.withValues(alpha: 0.05)]),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: currentTier.color.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Text(currentTier.emoji, style: const TextStyle(fontSize: 48)),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(currentTier.name, style: TextStyle(color: currentTier.color, fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                    const Text('Current Tier Status', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text('Next Tier Progress', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
        const SizedBox(height: 16),
        Obx(() => _ProgressCard(label: 'Followers', current: controller.followerCount.value, target: 5000, color: AppColors.primary)),
        Obx(() => const _ProgressCard(label: 'Streams This Month', current: 8, target: 15, color: AppColors.secondary)),
        const _ProgressCard(label: 'Account Verification', current: 1, target: 1, color: AppColors.info),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppColors.coinGold.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.coinGold.withValues(alpha: 0.3))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Monthly Bonus Reward', style: TextStyle(color: AppColors.coinGold, fontSize: 14, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.monetization_on_rounded, color: AppColors.coinGold, size: 32),
                  const SizedBox(width: 12),
                  Text('+${currentTier.monthlyBonus} Coins', style: const TextStyle(color: AppColors.coinGold, fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Bonus will be credited to your wallet on the 1st of every month.', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(height: 32),
        GradientButton(text: 'VIEW CREATOR FUND', onPressed: () => Get.toNamed(AppRoutes.creatorFund)),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final String label;
  final int current, target;
  final Color color;
  const _ProgressCard({required this.label, required this.current, required this.target, required this.color});

  @override
  Widget build(BuildContext context) {
    final progress = (current / target).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              Text('$current / $target', style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: progress, minHeight: 6, backgroundColor: AppColors.surface, valueColor: AlwaysStoppedAnimation<Color>(color))),
        ],
      ),
    );
  }
}

class _ProgramTier {
  final String id, name, emoji;
  final Color color;
  final List<String> requirements, benefits;
  final int monthlyBonus;
  const _ProgramTier({required this.id, required this.name, required this.emoji, required this.color, required this.requirements, required this.benefits, required this.monthlyBonus});
}
