import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';
import '../controllers/tournament_controller.dart';

/// Full tournament bracket screen with live match simulation.
class TournamentBracketScreen extends StatefulWidget {
  const TournamentBracketScreen({super.key});

  @override
  State<TournamentBracketScreen> createState() =>
      _TournamentBracketScreenState();
}

class _TournamentBracketScreenState extends State<TournamentBracketScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  late TournamentController _ctrl;
  final String _tournamentId =
      (Get.arguments as Map<String, dynamic>?)?['tournamentId'] as String? ??
          't1';

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _ctrl = Get.isRegistered<TournamentController>()
        ? Get.find<TournamentController>()
        : Get.put(TournamentController());
    _ctrl.loadTournamentDetail(_tournamentId);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
        final t = _ctrl.activeTournament.value;
        if (_ctrl.isLoading.value || t == null) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }
        return NestedScrollView(
          headerSliverBuilder: (_, __) => [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: AppColors.background,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded,
                    color: AppColors.white),
                onPressed: () => Get.back(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: _TournamentHero(tournament: t),
              ),
              bottom: TabBar(
                controller: _tab,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.grey,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                tabs: const [
                  Tab(text: '🏆 Bracket'),
                  Tab(text: '👥 Players'),
                  Tab(text: '📊 Stats'),
                ],
              ),
            ),
          ],
          body: TabBarView(
            controller: _tab,
            children: [
              _BracketTab(tournament: t, ctrl: _ctrl),
              _PlayersTab(tournament: t, ctrl: _ctrl),
              _StatsTab(tournament: t),
            ],
          ),
        );
      }),
    );
  }
}

// ─── Hero ────────────────────────────────────────────────────────────────────

class _TournamentHero extends StatelessWidget {
  final TournamentData tournament;
  const _TournamentHero({required this.tournament});

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A0533), Color(0xFF2D0B5A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('🏆', style: TextStyle(fontSize: 28)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.name,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Poppins')),
                    Text(t.description,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ]),
            ),
            _StatusPill(status: t.status),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Stat(
                label: 'Prize Pool',
                value: '${(t.prizePool / 1000).toStringAsFixed(0)}K',
                color: AppColors.coinGold),
            const SizedBox(width: 16),
            _Stat(
                label: 'Players',
                value: '${t.participants.length}/${t.maxParticipants}',
                color: AppColors.primary),
            const SizedBox(width: 16),
            _Stat(
                label: 'Round',
                value: '${t.currentRound}/${t.totalRounds}',
                color: AppColors.secondary),
          ]),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final TournamentStatus status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (status) {
      case TournamentStatus.live:
        color = AppColors.liveRed;
        label = '🔴 LIVE';
        break;
      case TournamentStatus.registrationOpen:
        color = AppColors.success;
        label = '✅ OPEN';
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w800)),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins')),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11)),
        ],
      );
}

// ─── Bracket Tab ─────────────────────────────────────────────────────────────

class _BracketTab extends StatelessWidget {
  final TournamentData tournament;
  final TournamentController ctrl;
  const _BracketTab({required this.tournament, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    if (t.bracket.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🏆', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            const Text('Bracket not generated yet',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            const SizedBox(height: 8),
            const Text('Registration is still open',
                style: TextStyle(color: AppColors.grey, fontSize: 12)),
            if (t.status == TournamentStatus.registrationOpen) ...[
              const SizedBox(height: 20),
              Obx(() => GradientButton(
                    text: ctrl.isCurrentUserRegistered.value
                        ? '✅ Registered'
                        : 'Register Now',
                    isLoading: ctrl.isRegistering.value,
                    onPressed: ctrl.isCurrentUserRegistered.value
                        ? null
                        : () => ctrl.registerForTournament(t.id),
                  )),
            ],
          ],
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(t.totalRounds, (roundIdx) {
            final round = roundIdx + 1;
            final matches = t.matchesForRound(round);
            final roundLabel = _roundLabel(round, t.totalRounds);
            return _RoundColumn(
              label: roundLabel,
              matches: matches,
              participants: t.participants,
              isCurrentRound: round == t.currentRound,
              ctrl: ctrl,
              tournament: t,
            );
          }),
        ),
      ),
    );
  }

  String _roundLabel(int round, int total) {
    if (round == total) return '🏆 Final';
    if (round == total - 1) return '🥈 Semi-Final';
    if (round == total - 2) return '🥉 Quarter-Final';
    return 'Round $round';
  }
}

class _RoundColumn extends StatelessWidget {
  final String label;
  final List<TournamentMatch> matches;
  final List<TournamentParticipant> participants;
  final bool isCurrentRound;
  final TournamentController ctrl;
  final TournamentData tournament;

  const _RoundColumn({
    required this.label,
    required this.matches,
    required this.participants,
    required this.isCurrentRound,
    required this.ctrl,
    required this.tournament,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        children: [
          // Round header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: isCurrentRound ? AppColors.primaryGradient : null,
              color: isCurrentRound ? null : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color:
                      isCurrentRound ? Colors.transparent : AppColors.border),
            ),
            child: Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: isCurrentRound
                        ? AppColors.white
                        : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 12),
          ...matches.map((m) => _MatchCard(
                match: m,
                participants: participants,
                ctrl: ctrl,
                tournament: tournament,
              )),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final TournamentMatch match;
  final List<TournamentParticipant> participants;
  final TournamentController ctrl;
  final TournamentData tournament;

  const _MatchCard({
    required this.match,
    required this.participants,
    required this.ctrl,
    required this.tournament,
  });

  TournamentParticipant? _find(String? uid) =>
      uid == null ? null : participants.firstWhereOrNull((p) => p.uid == uid);

  @override
  Widget build(BuildContext context) {
    final p1 = _find(match.player1Id);
    final p2 = _find(match.player2Id);
    final isLive = match.status == MatchStatus.live;
    final isDone = match.status == MatchStatus.completed;
    final isBye = match.status == MatchStatus.bye;

    return GestureDetector(
      onTap: () {
        if (match.status == MatchStatus.scheduled && p1 != null && p2 != null) {
          HapticFeedback.mediumImpact();
          ctrl.startLiveMatchSimulation(match);
          Get.snackbar('Match Started!',
              '${p1.displayName} vs ${p2.displayName} — Live!',
              backgroundColor: AppColors.liveRed);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isLive
              ? AppColors.liveRed.withValues(alpha: 0.08)
              : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isLive
                ? AppColors.liveRed.withValues(alpha: 0.5)
                : isDone
                    ? AppColors.success.withValues(alpha: 0.3)
                    : AppColors.border,
          ),
        ),
        child: Column(
          children: [
            if (isLive)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: const BoxDecoration(
                  color: AppColors.liveRed,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
                ),
                child: const Text('🔴 LIVE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
              ),
            if (isBye)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.grey.withValues(alpha: 0.3),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(11)),
                ),
                child: const Text('BYE',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
              ),
            _PlayerRow(
              participant: p1,
              score: match.player1Score,
              isWinner: isDone && match.winnerId == match.player1Id,
              isLoser: isDone && match.winnerId != match.player1Id,
            ),
            Container(height: 1, color: AppColors.border),
            _PlayerRow(
              participant: p2,
              score: match.player2Score,
              isWinner: isDone && match.winnerId == match.player2Id,
              isLoser: isDone && match.winnerId != match.player2Id,
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  final TournamentParticipant? participant;
  final int score;
  final bool isWinner;
  final bool isLoser;

  const _PlayerRow({
    required this.participant,
    required this.score,
    required this.isWinner,
    required this.isLoser,
  });

  @override
  Widget build(BuildContext context) {
    if (participant == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              border:
                  Border.all(color: AppColors.border, style: BorderStyle.solid),
            ),
            child: const Icon(Icons.person_outline_rounded,
                color: AppColors.grey, size: 16),
          ),
          const SizedBox(width: 8),
          const Text('TBD',
              style: TextStyle(color: AppColors.grey, fontSize: 12)),
        ]),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isWinner
            ? AppColors.success.withValues(alpha: 0.06)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(children: [
        UserAvatar(url: participant!.avatar, size: 28),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            participant!.displayName,
            style: TextStyle(
              color: isLoser ? AppColors.grey : AppColors.white,
              fontSize: 11,
              fontWeight: isWinner ? FontWeight.w700 : FontWeight.w500,
              decoration: isLoser ? TextDecoration.lineThrough : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (score > 0)
          Text(
            score.toString(),
            style: TextStyle(
              color: isWinner ? AppColors.success : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (isWinner)
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(Icons.emoji_events_rounded,
                color: AppColors.coinGold, size: 14),
          ),
      ]),
    );
  }
}

// ─── Players Tab ─────────────────────────────────────────────────────────────

class _PlayersTab extends StatelessWidget {
  final TournamentData tournament;
  final TournamentController ctrl;
  const _PlayersTab({required this.tournament, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    final sorted = List<TournamentParticipant>.from(t.participants)
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        // Registration CTA
        if (t.status == TournamentStatus.registrationOpen &&
            !ctrl.isCurrentUserRegistered.value)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Obx(() => GradientButton(
                  text: 'Register Now — ${t.entryFee} Coins',
                  isLoading: ctrl.isRegistering.value,
                  onPressed: () => ctrl.registerForTournament(t.id),
                )),
          ),
        if (ctrl.isCurrentUserRegistered.value)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.success.withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 18),
              SizedBox(width: 8),
              Text('You are registered for this tournament',
                  style: TextStyle(
                      color: AppColors.success,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ]),
          ),
        Text('Participants (${t.participants.length}/${t.maxParticipants})',
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        if (sorted.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('No participants yet',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 14)),
            ),
          ),
        ...sorted.asMap().entries.map((e) {
          final rank = e.key + 1;
          final p = e.value;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: rank == 1
                  ? AppColors.coinGold.withValues(alpha: 0.06)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: rank == 1
                    ? AppColors.coinGold.withValues(alpha: 0.3)
                    : AppColors.border,
              ),
            ),
            child: Row(children: [
              SizedBox(
                width: 32,
                child: Text(
                  rank == 1
                      ? '🥇'
                      : rank == 2
                          ? '🥈'
                          : rank == 3
                              ? '🥉'
                              : '#$rank',
                  style: TextStyle(
                      fontSize: rank <= 3 ? 20 : 14,
                      color: AppColors.grey,
                      fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 10),
              UserAvatar(url: p.avatar, size: 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.displayName,
                          style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                      Text('Seed #${p.seed} · ${p.wins}W ${p.losses}L',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11)),
                    ]),
              ),
              Text(
                '${(p.totalScore / 1000).toStringAsFixed(1)}K pts',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700),
              ),
            ]),
          );
        }),
      ],
    );
  }
}

// ─── Stats Tab ───────────────────────────────────────────────────────────────

class _StatsTab extends StatelessWidget {
  final TournamentData tournament;
  const _StatsTab({required this.tournament});

  @override
  Widget build(BuildContext context) {
    final t = tournament;
    final completedMatches = t.bracket.where((m) => m.isCompleted).toList();
    final totalMatches =
        t.bracket.where((m) => m.status != MatchStatus.bye).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Overview cards
        Row(children: [
          Expanded(
              child: _StatCard(
                  label: 'Total Matches',
                  value: '$totalMatches',
                  icon: Icons.sports_kabaddi_rounded,
                  color: AppColors.primary)),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  label: 'Completed',
                  value: '${completedMatches.length}',
                  icon: Icons.check_circle_rounded,
                  color: AppColors.success)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: _StatCard(
                  label: 'Prize Pool',
                  value: '${(t.prizePool / 1000).toStringAsFixed(0)}K',
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.coinGold)),
          const SizedBox(width: 10),
          Expanded(
              child: _StatCard(
                  label: 'Entry Fee',
                  value: t.entryFee == 0 ? 'FREE' : '${t.entryFee}',
                  icon: Icons.monetization_on_rounded,
                  color: AppColors.warning)),
        ]),
        const SizedBox(height: 20),
        // Prize distribution
        const Text('Prize Distribution',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...[
          _PrizeTier(
              place: '🥇 1st Place',
              amount: (t.prizePool * 0.5).toInt(),
              color: AppColors.coinGold),
          _PrizeTier(
              place: '🥈 2nd Place',
              amount: (t.prizePool * 0.3).toInt(),
              color: AppColors.grey),
          _PrizeTier(
              place: '🥉 3rd–4th Place',
              amount: (t.prizePool * 0.1).toInt(),
              color: const Color(0xFFCD7F32)),
        ].map((tier) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: tier.color.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: tier.color.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Text(tier.place,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const Spacer(),
                Row(children: [
                  const Icon(Icons.monetization_on_rounded,
                      color: AppColors.coinGold, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    '${(tier.amount / 1000).toStringAsFixed(0)}K coins',
                    style: TextStyle(
                        color: tier.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w700),
                  ),
                ]),
              ]),
            )),
        if (t.winnerId != null) ...[
          const SizedBox(height: 20),
          const Text('🏆 Tournament Winner',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Builder(builder: (_) {
            final winner = t.participantById(t.winnerId!);
            if (winner == null) return const SizedBox();
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                UserAvatar(url: winner.avatar, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(winner.displayName,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Poppins')),
                        Text(
                            '${winner.wins} wins · ${(t.prizePool * 0.5 / 1000).toStringAsFixed(0)}K coins earned',
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                      ]),
                ),
                const Text('🏆', style: TextStyle(fontSize: 36)),
              ]),
            );
          }),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins')),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 11)),
        ]),
      );
}

class _PrizeTier {
  final String place;
  final int amount;
  final Color color;
  const _PrizeTier(
      {required this.place, required this.amount, required this.color});
}
