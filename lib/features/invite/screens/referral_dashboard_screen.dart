import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Referral Dashboard Screen ------------------------------------------------
class ReferralDashboardScreen extends StatefulWidget {
  const ReferralDashboardScreen({super.key});
  @override
  State<ReferralDashboardScreen> createState() =>
      _ReferralDashboardScreenState();
}

class _ReferralDashboardScreenState extends State<ReferralDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  final _inviteCode = MockData.currentUser.inviteCode ?? 'DEMO2024';

  // Mock referral data
  static final _referrals = [
    _Referral(
        name: 'Luna Star',
        avatar: 'https://i.pravatar.cc/150?img=5',
        joinedAt: DateTime.now().subtract(const Duration(days: 5)),
        coinsEarned: 500,
        status: 'active',),
    _Referral(
        name: 'Alex Gamer',
        avatar: 'https://i.pravatar.cc/150?img=8',
        joinedAt: DateTime.now().subtract(const Duration(days: 12)),
        coinsEarned: 500,
        status: 'active',),
    _Referral(
        name: 'Sofia',
        avatar: 'https://i.pravatar.cc/150?img=9',
        joinedAt: DateTime.now().subtract(const Duration(days: 20)),
        coinsEarned: 500,
        status: 'active',),
    _Referral(
        name: 'Kai ??',
        avatar: 'https://i.pravatar.cc/150?img=12',
        joinedAt: DateTime.now().subtract(const Duration(days: 30)),
        coinsEarned: 500,
        status: 'inactive',),
  ];

  static const _milestones = [
    _Milestone(count: 1, reward: '500 Coins', emoji: '??', achieved: true),
    _Milestone(
        count: 5, reward: '3,000 Coins + Badge', emoji: '??', achieved: false,),
    _Milestone(
        count: 10,
        reward: '8,000 Coins + Frame',
        emoji: '???',
        achieved: false,),
    _Milestone(
        count: 25,
        reward: '25,000 Coins + Title',
        emoji: '??',
        achieved: false,),
    _Milestone(
        count: 50, reward: '60,000 Coins + VIP', emoji: '??', achieved: false,),
    _Milestone(
        count: 100,
        reward: '150,000 Coins + SVIP',
        emoji: '??',
        achieved: false,),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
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
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white,),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _ReferralHeader(
                inviteCode: _inviteCode,
                totalReferrals: _referrals.length,
                totalEarned: _referrals.fold(0, (s, r) => s + r.coinsEarned),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: 'Overview'),
                Tab(text: 'My Referrals'),
                Tab(text: 'Milestones'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _OverviewTab(inviteCode: _inviteCode),
            _ReferralsTab(referrals: _referrals),
            _MilestonesTab(
                milestones: _milestones, currentCount: _referrals.length,),
          ],
        ),
      ),
    );
  }
}

class _ReferralHeader extends StatelessWidget {
  final String inviteCode;
  final int totalReferrals, totalEarned;
  const _ReferralHeader(
      {required this.inviteCode,
      required this.totalReferrals,
      required this.totalEarned,});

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
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16,),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Text('No posts', style: TextStyle(fontSize: 28)),
            SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Invite & Earn',
                  style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',),),
              Text('Earn coins for every friend you invite',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 12),),
            ],),
          ],),
          const SizedBox(height: 14),
          Row(children: [
            _HeaderStat('Referrals', '$totalReferrals', AppColors.primary),
            const SizedBox(width: 16),
            _HeaderStat('Coins Earned', _fmt(totalEarned), AppColors.coinGold),
            const SizedBox(width: 16),
            _HeaderStat('Your Code', inviteCode, AppColors.success),
          ],),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _HeaderStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _HeaderStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value,
            style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                fontFamily: 'Poppins',),),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10),),
      ],);
}

class _OverviewTab extends StatelessWidget {
  final String inviteCode;
  const _OverviewTab({required this.inviteCode});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // QR Code
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            QrImageView(
                data: 'https://sashlive.app/invite/$inviteCode',
                version: QrVersions.auto,
                size: 160,),
            const SizedBox(height: 10),
            Text(inviteCode,
                style: const TextStyle(
                    color: Colors.black,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    fontFamily: 'Poppins',),),
            const Text('Scan or share your invite code',
                style: TextStyle(color: Colors.black54, fontSize: 12),),
          ],),
        ),
        const SizedBox(height: 14),
        // Share buttons
        Row(children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: inviteCode));
                Get.snackbar('Copied!', 'Invite code copied to clipboard',
                    backgroundColor: AppColors.success,
                    colorText: Colors.white,);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.copy_rounded,
                          color: AppColors.white, size: 18,),
                      SizedBox(width: 6),
                      Text('Copy Code',
                          style: TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,),),
                    ],),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => Get.snackbar(
                  '?? Sharing...', 'Opening share sheet...',
                  backgroundColor: AppColors.info, colorText: Colors.white,),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.share_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text('Share Link',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,),),
                    ],),
              ),
            ),
          ),
        ],),
        const SizedBox(height: 16),
        // How it works
        const Text('How It Works',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 10),
        ...[
          const _HowStep('1', 'Share your invite code or link with friends',
              Icons.share_rounded, AppColors.primary,),
          const _HowStep('2', 'Friend signs up using your code',
              Icons.person_add_rounded, AppColors.secondary,),
          const _HowStep('3', 'Friend completes their first stream or purchase',
              Icons.videocam_rounded, AppColors.info,),
          const _HowStep('4', 'You both earn 500 coins!',
              Icons.monetization_on_rounded, AppColors.coinGold,),
        ].map((s) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: s.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(s.step,
                        style: TextStyle(
                            color: s.color,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,),),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(s.desc,
                        style: const TextStyle(
                            color: AppColors.white, fontSize: 12,),),),
                Icon(s.icon, color: s.color, size: 18),
              ],),
            ),),
      ],
    );
  }
}

class _HowStep {
  final String step, desc;
  final IconData icon;
  final Color color;
  const _HowStep(this.step, this.desc, this.icon, this.color);
}

class _ReferralsTab extends StatelessWidget {
  final List<_Referral> referrals;
  const _ReferralsTab({required this.referrals});

  @override
  Widget build(BuildContext context) {
    if (referrals.isEmpty) {
      return const Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('No posts', style: TextStyle(fontSize: 56)),
          SizedBox(height: 12),
          Text('No referrals yet',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,),),
          SizedBox(height: 8),
          Text('Share your invite code to start earning!',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),),
        ],),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: referrals.length,
      itemBuilder: (_, i) {
        final r = referrals[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),),
          child: Row(children: [
            CircleAvatar(radius: 20, backgroundImage: NetworkImage(r.avatar)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.name,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,),),
                    Text(
                      'Joined ${_timeAgo(r.joinedAt)}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11,),
                    ),
                  ],),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Row(children: [
                const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold, size: 12,),
                const SizedBox(width: 3),
                Text('+${r.coinsEarned}',
                    style: const TextStyle(
                        color: AppColors.coinGold,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,),),
              ],),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: r.status == 'active'
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.grey.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(r.status,
                    style: TextStyle(
                        color: r.status == 'active'
                            ? AppColors.success
                            : AppColors.grey,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,),),
              ),
            ],),
          ],),
        );
      },
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return '${diff.inMinutes}m ago';
  }
}

class _MilestonesTab extends StatelessWidget {
  final List<_Milestone> milestones;
  final int currentCount;
  const _MilestonesTab({required this.milestones, required this.currentCount});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: milestones.length,
      itemBuilder: (_, i) {
        final m = milestones[i];
        final progress = (currentCount / m.count).clamp(0.0, 1.0);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: m.achieved
                ? AppColors.success.withValues(alpha: 0.06)
                : AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: m.achieved
                  ? AppColors.success.withValues(alpha: 0.3)
                  : AppColors.border,
              width: m.achieved ? 1.5 : 1,
            ),
          ),
          child: Row(children: [
            Text(m.emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Text('${m.count} Referrals',
                          style: TextStyle(
                              color: m.achieved
                                  ? AppColors.success
                                  : AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,),),
                      if (m.achieved) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.check_circle_rounded,
                            color: AppColors.success, size: 14,),
                      ],
                    ],),
                    Text(m.reward,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11,),),
                    if (!m.achieved) ...[
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 5,
                          backgroundColor: AppColors.border,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('$currentCount / ${m.count}',
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 10,),),
                    ],
                  ],),
            ),
          ],),
        );
      },
    );
  }
}

class _Referral {
  final String name, avatar, status;
  final DateTime joinedAt;
  final int coinsEarned;
  const _Referral(
      {required this.name,
      required this.avatar,
      required this.joinedAt,
      required this.coinsEarned,
      required this.status,});
}

class _Milestone {
  final int count;
  final String reward, emoji;
  final bool achieved;
  const _Milestone(
      {required this.count,
      required this.reward,
      required this.emoji,
      required this.achieved,});
}

