import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/family_model.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

// --- Family War Screen --------------------------------------------------------
class FamilyWarScreen extends StatefulWidget {
  const FamilyWarScreen({super.key});
  @override
  State<FamilyWarScreen> createState() => _FamilyWarScreenState();
}

class _FamilyWarScreenState extends State<FamilyWarScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  late AnimationController _pulseCtrl;
  Timer? _timer;

  // Mock war data
  final _myFamily = MockData.families.first;
  final _enemyFamily = MockData.families.last;

  final RxInt _myScore = 45000.obs;
  final RxInt _enemyScore = 38000.obs;
  final RxInt _timeLeft = (3600 * 6).obs; // 6 hours

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    _pulseCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_timeLeft.value > 0) _timeLeft.value--;
    });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _pulseCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String _fmtTime(int secs) {
    final h = secs ~/ 3600;
    final m = (secs % 3600) ~/ 60;
    final s = secs % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _WarHeader(
                myFamily: _myFamily,
                enemyFamily: _enemyFamily,
                myScore: _myScore,
                enemyScore: _enemyScore,
                timeLeft: _timeLeft,
                fmtTime: _fmtTime,
                pulseCtrl: _pulseCtrl,
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                color: AppColors.background,
                child: TabBar(
                  controller: _tabCtrl,
                  indicatorColor: AppColors.primary,
                  indicatorWeight: 3,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.grey,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, fontFamily: 'Poppins'),
                  tabs: const [
                    Tab(text: 'Battle'),
                    Tab(text: 'Rankings'),
                    Tab(text: 'History'),
                  ],
                ),
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _BattleTab(
                myFamily: _myFamily,
                enemyFamily: _enemyFamily,
                myScore: _myScore,
                enemyScore: _enemyScore,),
            _RankingsTab(),
            _HistoryTab(),
          ],
        ),
      ),
    );
  }
}

class _WarHeader extends StatelessWidget {
  final FamilyModel myFamily, enemyFamily;
  final RxInt myScore, enemyScore, timeLeft;
  final String Function(int) fmtTime;
  final AnimationController pulseCtrl;

  const _WarHeader(
      {required this.myFamily,
      required this.enemyFamily,
      required this.myScore,
      required this.enemyScore,
      required this.timeLeft,
      required this.fmtTime,
      required this.pulseCtrl,});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF2D0B5A), Color(0xFF1A0533)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 60, 20, 20,),
      child: Column(children: [
        // VS display
        Row(children: [
          Expanded(child: _FamilyDisplay(family: myFamily, isMyFamily: true)),
          const SizedBox(width: 12),
          Column(children: [
            AnimatedBuilder(
              animation: pulseCtrl,
              builder: (_, __) => Transform.scale(
                scale: 1.0 + pulseCtrl.value * 0.15,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: AppColors.liveGradient,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.6),
                          blurRadius: 20,
                          spreadRadius: 2,),
                    ],
                  ),
                  child: const Center(
                      child: Text('⚔️', style: TextStyle(fontSize: 32)),),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text('VERSUS',
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontFamily: 'Poppins',),),
          ],),
          const SizedBox(width: 12),
          Expanded(
              child: _FamilyDisplay(family: enemyFamily, isMyFamily: false),),
        ],),
        const SizedBox(height: 24),
        // Score bar
        Obx(() {
          final total = myScore.value + enemyScore.value;
          final myPct = total > 0 ? myScore.value / total : 0.5;
          return Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(_fmt(myScore.value),
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',),),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.rankGold.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer_outlined, color: AppColors.rankGold, size: 14),
                    const SizedBox(width: 4),
                    Text(fmtTime(timeLeft.value),
                        style: const TextStyle(
                            color: AppColors.rankGold,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins')),
                  ],
                ),
              ),
              Text(_fmt(enemyScore.value),
                  style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',),),
            ],),
            const SizedBox(height: 10),
            Container(
              height: 16,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 2))
                ]
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Row(children: [
                  Expanded(
                    flex: (myPct * 100).toInt(),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)])
                      ),
                    ),
                  ),
                  Expanded(
                    flex: ((1 - myPct) * 100).toInt(),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)])
                      ),
                    ),
                  ),
                ],),
              ),
            ),
          ],);
        }),
      ],),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _FamilyDisplay extends StatelessWidget {
  final FamilyModel family;
  final bool isMyFamily;
  const _FamilyDisplay({required this.family, required this.isMyFamily});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          UserAvatar(url: family.logoUrl ?? '', size: 64),
          const SizedBox(height: 8),
          Text(family.name,
              style: TextStyle(
                color: isMyFamily ? const Color(0xFFA855F7) : const Color(0xFFF43F5E),
                fontSize: 13,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,),
          Text('LEVEL ${family.level}',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5),),
        ],
      );
}

class _BattleTab extends StatelessWidget {
  final FamilyModel myFamily, enemyFamily;
  final RxInt myScore, enemyScore;
  const _BattleTab(
      {required this.myFamily,
      required this.enemyFamily,
      required this.myScore,
      required this.enemyScore,});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        // Contribute button
        GestureDetector(
          onTap: () {
            HapticFeedback.heavyImpact();
            myScore.value += 1000;
            Get.snackbar(
                '🚀 +1,000 Points!', 'You contributed to the family war!',
                backgroundColor: AppColors.primary,
                colorText: Colors.white,
                icon: const Icon(Icons.flash_on_rounded, color: Colors.white),
                duration: const Duration(seconds: 2),);
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              gradient: AppColors.liveGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),),
              ],
            ),
            child: const Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('🔥', style: TextStyle(fontSize: 24)),
              SizedBox(width: 12),
              Text('CONTRIBUTE TO WAR',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                      fontFamily: 'Poppins',),),
            ],),),
          ),
        ),
        const SizedBox(height: 24),
        // How to earn points
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('HOW TO EARN POINTS',
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    fontFamily: 'Poppins',),),
            const SizedBox(height: 16),
            ...[
              const _PointRow('Send gifts during live streams', '+10 pts per coin'),
              const _PointRow('Go live for 30+ minutes', '+500 pts'),
              const _PointRow('Get new followers', '+50 pts each'),
              const _PointRow('Complete daily missions', '+200 pts'),
              const _PointRow('Win PK battles', '+1,000 pts'),
            ].map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(children: [
                    const Icon(Icons.add_circle_outline_rounded,
                        color: AppColors.success, size: 16,),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(r.action,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13, fontFamily: 'Poppins'),),),
                    Text(r.points,
                        style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins'),),
                  ],),
                ),),
          ],),
        ),
        const SizedBox(height: 24),
        // Top contributors
        const Text('TOP CONTRIBUTORS',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
                fontFamily: 'Poppins',),),
        const SizedBox(height: 12),
        ...MockData.users.take(5).toList().asMap().entries.map((e) {
          final rank = e.key + 1;
          final user = e.value;
          final isTop = rank <= 3;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isTop ? AppColors.rankGold.withValues(alpha: 0.05) : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: isTop ? AppColors.rankGold.withValues(alpha: 0.2) : AppColors.border,),
            ),
            child: Row(children: [
              SizedBox(
                width: 32,
                child: Text(
                    rank == 1 ? '🥇' : rank == 2 ? '🥈' : rank == 3 ? '🥉' : '#$rank',
                    style: TextStyle(
                        fontSize: isTop ? 22 : 14,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins')),
              ),
              const SizedBox(width: 12),
              UserAvatar(url: user.avatar, size: 40),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(user.displayName,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins'),),),
              Text('${_fmt((rank * 8000 + 5000))} pts',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins'),),
            ],),
          );
        }),
      ],
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _PointRow {
  final String action, points;
  const _PointRow(this.action, this.points);
}

class _RankingsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: MockData.families.length,
      itemBuilder: (_, i) {
        final family = MockData.families[i];
        final isTop = i <= 2;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isTop ? AppColors.rankGold.withValues(alpha: 0.05) : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: isTop ? AppColors.rankGold.withValues(alpha: 0.2) : AppColors.border,),
          ),
          child: Row(children: [
            SizedBox(
              width: 36,
              child: Text(
                  i == 0 ? '🥇' : i == 1 ? '🥈' : i == 2 ? '🥉' : '#${i + 1}',
                  style: TextStyle(
                      fontSize: isTop ? 24 : 14, fontWeight: FontWeight.w800, fontFamily: 'Poppins')),
            ),
            const SizedBox(width: 12),
            UserAvatar(url: family.logoUrl ?? '', size: 44),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(family.name,
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Poppins'),),
                  Text('${family.memberCount} members • Lv.${family.level}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11, fontFamily: 'Poppins'),),
                ],),),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${_fmt(family.weeklyCoins)} pts',
                  style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins'),),
              Text('RANK #${family.rank}',
                  style: const TextStyle(color: AppColors.grey, fontSize: 10, fontWeight: FontWeight.w600, fontFamily: 'Poppins'),),
            ],),
          ],),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _HistoryTab extends StatelessWidget {
  static const _history = [
    _WarResult(
        opponent: 'Gaming Legends 🎮',
        result: 'WIN',
        myScore: 45000,
        theirScore: 32000,
        date: '2 days ago',
        reward: '50,000 Coins',),
    _WarResult(
        opponent: 'Star Warriors ⚡',
        result: 'LOSS',
        myScore: 28000,
        theirScore: 41000,
        date: '5 days ago',
        reward: 'None',),
    _WarResult(
        opponent: 'Dance Crew 💃',
        result: 'WIN',
        myScore: 67000,
        theirScore: 45000,
        date: '1 week ago',
        reward: '80,000 Coins',),
    _WarResult(
        opponent: 'Music Masters 🎵',
        result: 'WIN',
        myScore: 52000,
        theirScore: 38000,
        date: '2 weeks ago',
        reward: '60,000 Coins',),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: _history.length,
      itemBuilder: (_, i) {
        final war = _history[i];
        final isWin = war.result == 'WIN';
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isWin ? const Color(0xFF10B981).withValues(alpha: 0.05) : const Color(0xFFEF4444).withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: isWin ? const Color(0xFF10B981).withValues(alpha: 0.2) : const Color(0xFFEF4444).withValues(alpha: 0.2)),
          ),
          child: Row(children: [
            Text(isWin ? '🏆' : '💔', style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('vs ${war.opponent}',
                      style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Poppins'),),
                  const SizedBox(height: 2),
                  Text(
                      '${_fmt(war.myScore)} vs ${_fmt(war.theirScore)} • ${war.date}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11, fontFamily: 'Poppins'),),
                  if (isWin)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('REWARD: ${war.reward}',
                          style: const TextStyle(
                              color: AppColors.rankGold,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Poppins')),
                    ),
                ],),),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isWin ? const Color(0xFF10B981).withValues(alpha: 0.15) : const Color(0xFFEF4444).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(war.result,
                  style: TextStyle(
                      color: isWin ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins')),
            ),
          ],),
        );
      },
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

class _WarResult {
  final String opponent, result, date, reward;
  final int myScore, theirScore;
  const _WarResult(
      {required this.opponent,
      required this.result,
      required this.myScore,
      required this.theirScore,
      required this.date,
      required this.reward,});
}

