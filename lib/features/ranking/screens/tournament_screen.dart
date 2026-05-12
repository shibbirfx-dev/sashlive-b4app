import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';

// --- Tournament Screen --------------------------------------------------------
class TournamentScreen extends StatefulWidget {
  const TournamentScreen({super.key});
  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  static final _activeTournaments = [
    _Tournament(
      id: 't1',
      name: '🏆 Weekly PK Championship',
      description: 'Top PK battle hosts compete for the crown',
      prize: 500000,
      prizeLabel: '500K Coins',
      participants: 128,
      maxParticipants: 256,
      startDate: DateTime.now().add(const Duration(hours: 2)),
      endDate: DateTime.now().add(const Duration(days: 7)),
      status: TournamentStatus.upcoming,
      category: 'PK Battle',
      entryFee: 1000,
      gradient: [const Color(0xFFFF4D8D), const Color(0xFFFF8C42)],
      icon: '⚔️',
    ),
    _Tournament(
      id: 't2',
      name: '🎵 Music Star Contest',
      description: 'Best music streamers battle for the top spot',
      prize: 300000,
      prizeLabel: '300K Coins',
      participants: 64,
      maxParticipants: 64,
      startDate: DateTime.now().subtract(const Duration(hours: 3)),
      endDate: DateTime.now().add(const Duration(days: 3)),
      status: TournamentStatus.live,
      category: 'Music',
      entryFee: 500,
      gradient: [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
      icon: '🎵',
    ),
    _Tournament(
      id: 't3',
      name: '💃 Dance Battle Royale',
      description: 'Show your moves and win big prizes',
      prize: 200000,
      prizeLabel: '200K Coins',
      participants: 32,
      maxParticipants: 64,
      startDate: DateTime.now().add(const Duration(days: 2)),
      endDate: DateTime.now().add(const Duration(days: 9)),
      status: TournamentStatus.upcoming,
      category: 'Dance',
      entryFee: 300,
      gradient: [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      icon: '💃',
    ),
    _Tournament(
      id: 't4',
      name: '🎮 Gaming Marathon',
      description: '24-hour gaming stream competition',
      prize: 150000,
      prizeLabel: '150K Coins',
      participants: 16,
      maxParticipants: 32,
      startDate: DateTime.now().add(const Duration(days: 5)),
      endDate: DateTime.now().add(const Duration(days: 6)),
      status: TournamentStatus.upcoming,
      category: 'Gaming',
      entryFee: 200,
      gradient: [const Color(0xFFF7971E), const Color(0xFFFFD200)],
      icon: '🎮',
    ),
  ];

  static final _pastTournaments = [
    _Tournament(
      id: 'p1',
      name: '👑 Star Host Monthly',
      description: 'Monthly top host competition',
      prize: 1000000,
      prizeLabel: '1M Coins',
      participants: 256,
      maxParticipants: 256,
      startDate: DateTime.now().subtract(const Duration(days: 30)),
      endDate: DateTime.now().subtract(const Duration(days: 23)),
      status: TournamentStatus.ended,
      category: 'All',
      entryFee: 2000,
      gradient: [const Color(0xFFFFD700), const Color(0xFFFFA500)],
      icon: '👑',
      winner: 'Luna Star 👑',
    ),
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
            expandedHeight: 160,
            pinned: true,
            backgroundColor: AppColors.background,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.white,
              ),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _TournamentHeader(),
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
                Tab(text: '🔴 Live'),
                Tab(text: '⏰ Upcoming'),
                Tab(text: '✅ Past'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _TournamentList(
              tournaments: _activeTournaments
                  .where((t) => t.status == TournamentStatus.live)
                  .toList(),
              emptyMsg: 'No live tournaments right now',
            ),
            _TournamentList(
              tournaments: _activeTournaments
                  .where((t) => t.status == TournamentStatus.upcoming)
                  .toList(),
              emptyMsg: 'No upcoming tournaments',
            ),
            _TournamentList(
              tournaments: _pastTournaments,
              emptyMsg: 'No past tournaments',
            ),
          ],
        ),
      ),
    );
  }
}

// --- Header -------------------------------------------------------------------
class _TournamentHeader extends StatelessWidget {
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
        20,
        MediaQuery.of(context).padding.top + 56,
        20,
        16,
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('🏆', style: TextStyle(fontSize: 28)),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tournaments',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  Text(
                    'Compete and win massive prizes',
                    style:
                        TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 14),
          Row(
            children: [
              _HeaderStat(
                  label: 'Active', value: '2', color: AppColors.liveRed),
              SizedBox(width: 16),
              _HeaderStat(
                label: 'Upcoming',
                value: '3',
                color: AppColors.warning,
              ),
              SizedBox(width: 16),
              _HeaderStat(
                label: 'Total Prize Pool',
                value: '1.15M',
                color: AppColors.coinGold,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _HeaderStat({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w900,
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
        ),
      ],
    );
  }
}

// --- Tournament List (Static Data) -------------------------------------------
class _TournamentList extends StatelessWidget {
  final List<_Tournament> tournaments;
  final String emptyMsg;
  const _TournamentList({required this.tournaments, required this.emptyMsg});

  @override
  Widget build(BuildContext context) {
    if (tournaments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              emptyMsg,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: tournaments.length,
      itemBuilder: (_, i) => _TournamentCard(tournament: tournaments[i]),
    );
  }
}

// --- Tournament Card ----------------------------------------------------------
class _TournamentCard extends StatefulWidget {
  final _Tournament tournament;
  const _TournamentCard({required this.tournament});
  @override
  State<_TournamentCard> createState() => _TournamentCardState();
}

class _TournamentCardState extends State<_TournamentCard> {
  bool _isRegistered = false;

  String _timeLabel() {
    final t = widget.tournament;
    if (t.status == TournamentStatus.live) {
      final diff = t.endDate.difference(DateTime.now());
      if (diff.inDays > 0) {
        return 'Ends in ${diff.inDays}d ${diff.inHours % 24}h';
      }
      return 'Ends in ${diff.inHours}h ${diff.inMinutes % 60}m';
    }
    if (t.status == TournamentStatus.upcoming) {
      final diff = t.startDate.difference(DateTime.now());
      if (diff.inDays > 0) return 'Starts in ${diff.inDays}d';
      if (diff.inHours > 0) return 'Starts in ${diff.inHours}h';
      return 'Starts in ${diff.inMinutes}m';
    }
    return 'Ended';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tournament;
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: [
              t.gradient[0].withValues(alpha: 0.15),
              t.gradient[1].withValues(alpha: 0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(
            color: t.gradient[0].withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: t.gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
              ),
              child: Row(
                children: [
                  Text(t.icon, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        Text(
                          t.description,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(status: t.status),
                ],
              ),
            ),
            // Body
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      _InfoChip(
                        icon: Icons.emoji_events_rounded,
                        label: t.prizeLabel,
                        color: AppColors.coinGold,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.people_rounded,
                        label: '${t.participants}/${t.maxParticipants}',
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      _InfoChip(
                        icon: Icons.timer_rounded,
                        label: _timeLabel(),
                        color: t.status == TournamentStatus.live
                            ? AppColors.liveRed
                            : AppColors.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Participants progress
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: t.participants / t.maxParticipants,
                      minHeight: 5,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(t.gradient[0]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Entry Fee',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.monetization_on_rounded,
                                  color: AppColors.coinGold,
                                  size: 14,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  t.entryFee == 0
                                      ? 'FREE'
                                      : '${t.entryFee} Coins',
                                  style: TextStyle(
                                    color: t.entryFee == 0
                                        ? AppColors.success
                                        : AppColors.coinGold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (t.status != TournamentStatus.ended)
                        GestureDetector(
                          onTap: () {
                            HapticFeedback.mediumImpact();
                            setState(() => _isRegistered = !_isRegistered);
                            if (!_isRegistered) {
                              Get.snackbar(
                                '✅ Registered!',
                                'You\'re registered for ${t.name}',
                                backgroundColor:
                                    AppColors.success.withValues(alpha: 0.9),
                                colorText: Colors.white,
                                duration: const Duration(seconds: 2),
                              );
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: _isRegistered
                                  ? null
                                  : LinearGradient(
                                      colors: t.gradient,
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                              color: _isRegistered ? AppColors.surface : null,
                              borderRadius: BorderRadius.circular(20),
                              border: _isRegistered
                                  ? Border.all(color: AppColors.border)
                                  : null,
                            ),
                            child: Text(
                              _isRegistered ? '? Registered' : 'Join Now',
                              style: TextStyle(
                                color: _isRegistered
                                    ? AppColors.textSecondary
                                    : Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      else if (t.winner != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.coinGold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.coinGold.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('👑', style: TextStyle(fontSize: 14)),
                              Text(
                                t.winner!,
                                style: const TextStyle(
                                  color: AppColors.coinGold,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    Get.toNamed(
      '/tournament-bracket',
      arguments: {'tournamentId': widget.tournament.id},
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final TournamentStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case TournamentStatus.live:
        color = AppColors.liveRed;
        label = '🔴 LIVE';
        break;
      case TournamentStatus.upcoming:
        color = AppColors.warning;
        label = '⏰ SOON';
        break;
      case TournamentStatus.ended:
        color = AppColors.grey;
        label = '✅ ENDED';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Data Models --------------------------------------------------------------
enum TournamentStatus { live, upcoming, ended }

class _Tournament {
  final String id;
  final String name;
  final String description;
  final int prize;
  final String prizeLabel;
  final int participants;
  final int maxParticipants;
  final DateTime startDate;
  final DateTime endDate;
  final TournamentStatus status;
  final String category;
  final int entryFee;
  final List<Color> gradient;
  final String icon;
  final String? winner;
  const _Tournament({
    required this.id,
    required this.name,
    required this.description,
    required this.prize,
    required this.prizeLabel,
    required this.participants,
    required this.maxParticipants,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.category,
    required this.entryFee,
    required this.gradient,
    required this.icon,
    this.winner,
  });
}
