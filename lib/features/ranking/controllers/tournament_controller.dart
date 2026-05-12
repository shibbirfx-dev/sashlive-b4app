import 'dart:async';
import 'dart:math';

import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:collection/collection.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Data models
// ─────────────────────────────────────────────────────────────────────────────

enum TournamentStatus { upcoming, registrationOpen, live, ended }

enum MatchStatus { scheduled, live, completed, bye }

class TournamentParticipant {
  final String uid;
  final String displayName;
  final String avatar;
  final int seed;
  int wins;
  int losses;
  int totalScore;

  TournamentParticipant({
    required this.uid,
    required this.displayName,
    required this.avatar,
    required this.seed,
    this.wins = 0,
    this.losses = 0,
    this.totalScore = 0,
  });

  factory TournamentParticipant.fromMap(Map<String, dynamic> m) =>
      TournamentParticipant(
        uid: m['uid'] as String,
        displayName: m['displayName'] as String,
        avatar: (m['avatar'] as String?) ?? '',
        seed: (m['seed'] as num?)?.toInt() ?? 0,
        wins: (m['wins'] as num?)?.toInt() ?? 0,
        losses: (m['losses'] as num?)?.toInt() ?? 0,
        totalScore: (m['totalScore'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'displayName': displayName,
        'avatar': avatar,
        'seed': seed,
        'wins': wins,
        'losses': losses,
        'totalScore': totalScore,
      };
}

class TournamentMatch {
  final String matchId;
  final int round; // 1 = first round, 2 = quarter-final, etc.
  final int position; // position within the round (0-indexed)
  String? player1Id;
  String? player2Id;
  String? winnerId;
  int player1Score;
  int player2Score;
  MatchStatus status;
  DateTime? scheduledAt;
  DateTime? completedAt;

  TournamentMatch({
    required this.matchId,
    required this.round,
    required this.position,
    this.player1Id,
    this.player2Id,
    this.winnerId,
    this.player1Score = 0,
    this.player2Score = 0,
    this.status = MatchStatus.scheduled,
    this.scheduledAt,
    this.completedAt,
  });

  factory TournamentMatch.fromMap(Map<String, dynamic> m) => TournamentMatch(
        matchId: m['matchId'] as String,
        round: (m['round'] as num).toInt(),
        position: (m['position'] as num).toInt(),
        player1Id: m['player1Id'] as String?,
        player2Id: m['player2Id'] as String?,
        winnerId: m['winnerId'] as String?,
        player1Score: (m['player1Score'] as num?)?.toInt() ?? 0,
        player2Score: (m['player2Score'] as num?)?.toInt() ?? 0,
        status: MatchStatus.values.firstWhere(
          (s) => s.name == (m['status'] as String?),
          orElse: () => MatchStatus.scheduled,
        ),
        scheduledAt: m['scheduledAt'] != null
            ? DateTime.parse(m['scheduledAt'] as String)
            : null,
        completedAt: m['completedAt'] != null
            ? DateTime.parse(m['completedAt'] as String)
            : null,
      );

  Map<String, dynamic> toMap() => {
        'matchId': matchId,
        'round': round,
        'position': position,
        'player1Id': player1Id,
        'player2Id': player2Id,
        'winnerId': winnerId,
        'player1Score': player1Score,
        'player2Score': player2Score,
        'status': status.name,
        'scheduledAt':
            scheduledAt?.toIso8601String(),
        'completedAt':
            completedAt?.toIso8601String(),
      };

  bool get isBye => player1Id == null || player2Id == null;
  bool get isCompleted => status == MatchStatus.completed;
}

class TournamentData {
  final String id;
  final String name;
  final String description;
  final int prizePool;
  final int entryFee;
  final int maxParticipants;
  final String category;
  TournamentStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final List<TournamentParticipant> participants;
  final List<TournamentMatch> bracket;
  int currentRound;
  String? winnerId;

  TournamentData({
    required this.id,
    required this.name,
    required this.description,
    required this.prizePool,
    required this.entryFee,
    required this.maxParticipants,
    required this.category,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.participants,
    required this.bracket,
    required this.currentRound,
    this.winnerId,
  });

  int get totalRounds =>
      participants.isEmpty ? 0 : (log(participants.length) / log(2)).ceil();

  List<TournamentMatch> get currentRoundMatches =>
      bracket.where((m) => m.round == currentRound).toList();

  List<TournamentMatch> matchesForRound(int round) =>
      bracket.where((m) => m.round == round).toList();

  TournamentParticipant? participantById(String uid) =>
      participants.firstWhereOrNull((p) => p.uid == uid);
}

// ─────────────────────────────────────────────────────────────────────────────
// Controller
// ─────────────────────────────────────────────────────────────────────────────

class TournamentController extends GetxController {
  final _db = ParseRepository.to;
  final _authController = Get.find<AuthController>();
  final _rng = Random();

  // State
  final RxList<TournamentData> tournaments = <TournamentData>[].obs;
  final Rx<TournamentData?> activeTournament = Rx<TournamentData?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isRegistering = false.obs;
  final RxBool isCurrentUserRegistered = false.obs;
  final RxString currentUserId = ''.obs;

  // Live match simulation
  final Rx<TournamentMatch?> liveMatch = Rx<TournamentMatch?>(null);
  Timer? _matchSimTimer;
  StreamSubscription<Map<String, dynamic>?>? _tournamentSub;

  @override
  void onInit() {
    super.onInit();
    currentUserId.value = _authController.currentUser.value?.uid ?? '';
    loadTournaments();
  }

  @override
  void onClose() {
    _matchSimTimer?.cancel();
    _tournamentSub?.cancel();
    super.onClose();
  }

  // ─── Load ──────────────────────────────────────────────────────────────────

  Future<void> loadTournaments() async {
    isLoading.value = true;
    try {
      if (MockService.enabled) {
        tournaments.value = _buildMockTournaments();
      } else {
        final results = await _db.getCollection(
          'Tournament',
          orderBy: 'startDate',
          descending: false,
          limit: 20,
        );
        tournaments.value = results
            .map((d) => _tournamentFromParse(d['objectId'], d))
            .toList();
      }
    } catch (e) {
      debugPrint('[TournamentController] loadTournaments error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadTournamentDetail(String tournamentId) async {
    isLoading.value = true;
    try {
      if (MockService.enabled) {
        final t = tournaments.firstWhereOrNull((t) => t.id == tournamentId);
        activeTournament.value = t;
        if (t != null) {
          isCurrentUserRegistered.value =
              t.participants.any((p) => p.uid == currentUserId.value);
        }
      } else {
        final data = await _db.getDoc('Tournament', tournamentId);
        if (data != null) {
          final t = _tournamentFromParse(tournamentId, data);
          activeTournament.value = t;
          isCurrentUserRegistered.value =
              t.participants.any((p) => p.uid == currentUserId.value);
          _listenToTournament(tournamentId);
        }
      }
    } catch (e) {
      debugPrint('[TournamentController] loadTournamentDetail error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // ─── Registration ──────────────────────────────────────────────────────────

  Future<bool> registerForTournament(String tournamentId) async {
    if (isRegistering.value) return false;
    isRegistering.value = true;

    try {
      final t = activeTournament.value ??
          tournaments.firstWhereOrNull((t) => t.id == tournamentId);
      if (t == null) return false;

      if (t.participants.length >= t.maxParticipants) {
        Get.snackbar('Tournament Full', 'This tournament is already full');
        return false;
      }

      if (MockService.enabled) {
        final mockUser = MockData.users.first;
        final participant = TournamentParticipant(
          uid: currentUserId.value.isEmpty ? mockUser.uid : currentUserId.value,
          displayName: mockUser.displayName,
          avatar: mockUser.avatar,
          seed: t.participants.length + 1,
        );
        t.participants.add(participant);
        isCurrentUserRegistered.value = true;
        activeTournament.refresh();
        Get.snackbar('Registered!', 'You\'re in the tournament!',
            backgroundColor: Get.theme.colorScheme.primary);
        return true;
      }

      final user = _authController.currentUser.value;
      if (user == null) return false;
      
      final data = await _db.getDoc('Tournament', tournamentId);
      if (data == null) return false;
      
      final participants = List<Map<String, dynamic>>.from(
          data['participants'] as List? ?? []);

      if (participants.any((p) => p['uid'] == user.uid)) {
        Get.snackbar('Error', 'Already registered');
        return false;
      }
      if (participants.length >= (data['maxParticipants'] as num)) {
        Get.snackbar('Error', 'Tournament is full');
        return false;
      }

      // Deduct entry fee
      final entryFee = (data['entryFee'] as num?)?.toInt() ?? 0;
      if (entryFee > 0) {
        final userData = await _db.getDoc('User', user.uid);
        final coins = (userData?['coins'] as num?)?.toInt() ?? 0;
        if (coins < entryFee) {
          Get.snackbar('Error', 'Insufficient coins');
          return false;
        }
        await _db.updateDoc('User', user.uid, {'coins': coins - entryFee});
      }

      participants.add({
        'uid': user.uid,
        'displayName': user.displayName,
        'avatar': user.avatar,
        'seed': participants.length + 1,
        'wins': 0,
        'losses': 0,
        'totalScore': 0,
      });

      await _db.updateDoc('Tournament', tournamentId, {'participants': participants});

      isCurrentUserRegistered.value = true;
      await loadTournamentDetail(tournamentId);
      Get.snackbar('Registered!', 'You\'re in the tournament!');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Registration failed: $e');
      return false;
    } finally {
      isRegistering.value = false;
    }
  }

  // ─── Bracket Generation ────────────────────────────────────────────────────

  /// Generates a single-elimination bracket from the participant list.
  /// Seeds are assigned by current ranking (totalScore desc).
  /// Byes are given to top seeds when participant count is not a power of 2.
  List<TournamentMatch> generateBracket(
      List<TournamentParticipant> participants) {
    final n = participants.length;
    if (n < 2) return [];

    // Sort by seed (ascending)
    final seeded = List<TournamentParticipant>.from(participants)
      ..sort((a, b) => a.seed.compareTo(b.seed));

    // Next power of 2 >= n
    int slots = 1;
    while (slots < n) {
      slots *= 2;
    }

    final totalRounds = (log(slots) / log(2)).ceil();
    final matches = <TournamentMatch>[];

    // Round 1: pair top seed vs bottom seed (standard bracket seeding)
    final round1Count = slots ~/ 2;
    for (int i = 0; i < round1Count; i++) {
      final p1Index = i;
      final p2Index = slots - 1 - i;
      final p1 = p1Index < seeded.length ? seeded[p1Index] : null;
      final p2 = p2Index < seeded.length ? seeded[p2Index] : null;

      final match = TournamentMatch(
        matchId: 'r1_m$i',
        round: 1,
        position: i,
        player1Id: p1?.uid,
        player2Id: p2?.uid,
        scheduledAt: DateTime.now().add(Duration(hours: i)),
      );

      // Auto-advance bye matches
      if (p2 == null && p1 != null) {
        match.winnerId = p1.uid;
        match.status = MatchStatus.bye;
      } else if (p1 == null && p2 != null) {
        match.winnerId = p2.uid;
        match.status = MatchStatus.bye;
      }

      matches.add(match);
    }

    // Subsequent rounds: placeholders filled as winners advance
    for (int round = 2; round <= totalRounds; round++) {
      final matchCount = slots ~/ pow(2, round).toInt();
      for (int i = 0; i < matchCount; i++) {
        matches.add(TournamentMatch(
          matchId: 'r${round}_m$i',
          round: round,
          position: i,
          scheduledAt: DateTime.now().add(Duration(days: round - 1)),
        ));
      }
    }

    return matches;
  }

  // ─── Match Result ──────────────────────────────────────────────────────────

  Future<bool> recordMatchResult({
    required String tournamentId,
    required String matchId,
    required String winnerId,
    required int player1Score,
    required int player2Score,
  }) async {
    try {
      final t = activeTournament.value;
      if (t == null) return false;

      final matchIdx = t.bracket.indexWhere((m) => m.matchId == matchId);
      if (matchIdx == -1) return false;

      final match = t.bracket[matchIdx];
      match.winnerId = winnerId;
      match.player1Score = player1Score;
      match.player2Score = player2Score;
      match.status = MatchStatus.completed;
      match.completedAt = DateTime.now();

      // Update participant stats
      final winner = t.participantById(winnerId);
      final loserId =
          match.player1Id == winnerId ? match.player2Id : match.player1Id;
      final loser = loserId != null ? t.participantById(loserId) : null;

      if (winner != null) {
        winner.wins++;
        winner.totalScore += player1Score;
      }
      if (loser != null) {
        loser.losses++;
      }

      // Advance winner to next round
      _advanceWinner(t, match, winnerId);

      // Check if round is complete
      final roundMatches = t.matchesForRound(match.round);
      final allDone = roundMatches
          .every((m) => m.isCompleted || m.status == MatchStatus.bye);

      if (allDone) {
        final nextRound = match.round + 1;
        if (nextRound > t.totalRounds) {
          // Tournament over
          t.status = TournamentStatus.ended;
          t.winnerId = winnerId;
          _awardTournamentPrize(t, winnerId);
        } else {
          t.currentRound = nextRound;
        }
      }

      activeTournament.refresh();

      if (!MockService.enabled) {
        await _db.updateDoc('Tournament', tournamentId, _tournamentToParse(t));
      }

      return true;
    } catch (e) {
      debugPrint('[TournamentController] recordMatchResult error: $e');
      return false;
    }
  }

  /// Advances the winner of a match into the next round's bracket slot.
  void _advanceWinner(
      TournamentData t, TournamentMatch completedMatch, String winnerId) {
    final nextRound = completedMatch.round + 1;
    final nextPosition = completedMatch.position ~/ 2;

    final nextMatch = t.bracket.firstWhereOrNull(
        (m) => m.round == nextRound && m.position == nextPosition);

    if (nextMatch == null) return;

    // Even position → player1, odd position → player2
    if (completedMatch.position.isEven) {
      nextMatch.player1Id = winnerId;
    } else {
      nextMatch.player2Id = winnerId;
    }

    // If both players are now set, mark as scheduled
    if (nextMatch.player1Id != null && nextMatch.player2Id != null) {
      nextMatch.status = MatchStatus.scheduled;
    }
  }

  // ─── Prize Distribution ────────────────────────────────────────────────────

  Future<void> _awardTournamentPrize(TournamentData t, String winnerId) async {
    try {
      final winner = t.participantById(winnerId);
      if (winner == null) return;

      // Prize split: 1st=50%, 2nd=30%, 3rd-4th=10% each
      final firstPrize = (t.prizePool * 0.5).toInt();
      final secondPrize = (t.prizePool * 0.3).toInt();
      final thirdPrize = (t.prizePool * 0.1).toInt();

      // Find 2nd place: the finalist who lost to the winner
      final finalMatch = t.bracket.reversed.firstWhereOrNull(
        (m) =>
            m.isCompleted &&
            (m.player1Id == winnerId || m.player2Id == winnerId),
      );
      final secondPlaceId = finalMatch != null
          ? (finalMatch.player1Id == winnerId
              ? finalMatch.player2Id
              : finalMatch.player1Id)
          : null;

      // Find 3rd/4th place: semi-final losers
      final semiFinalRound = t.totalRounds - 1;
      final semiFinalLosers = t.bracket
          .where((m) => m.round == semiFinalRound && m.isCompleted)
          .map((m) => m.player1Id == m.winnerId ? m.player2Id : m.player1Id)
          .where((id) => id != null)
          .cast<String>()
          .toList();

      if (MockService.enabled) {
        final prizes = <String>[];
        prizes.add('🥇 ${winner.displayName}: $firstPrize coins');
        if (secondPlaceId != null) {
          final second = t.participantById(secondPlaceId);
          if (second != null) {
            prizes.add('🥈 ${second.displayName}: $secondPrize coins');
          }
        }
        for (final loserId in semiFinalLosers.take(2)) {
          final loser = t.participantById(loserId);
          if (loser != null) {
            prizes.add('🥉 ${loser.displayName}: $thirdPrize coins');
          }
        }
        Get.snackbar(
          '🏆 Tournament Complete!',
          prizes.join('\n'),
          duration: const Duration(seconds: 6),
          backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
          colorText: Colors.black,
        );
        return;
      }

      // Production: distribute prizes via Cloud Function
      final response = await ParseCloudFunction('processTournamentResult').execute(parameters: {
        'tournamentId': t.id,
        'winnerId': winnerId,
        // The cloud function in main.js handles first prize for now.
        // We can extend it for 2nd/3rd or call it multiple times.
      });

      if (response.success && response.result != null) {
        Get.snackbar(
          '🏆 Tournament Winner!',
          '${winner.displayName} wins ${response.result['prizeAwarded']} coins!',
          duration: const Duration(seconds: 5),
          backgroundColor: AppColors.coinGold.withValues(alpha: 0.9),
          colorText: Colors.black,
        );
      } else {
        Get.log('Tournament prize distribution failed: ${response.error?.message}');
      }
    } catch (e) {
      debugPrint('[TournamentController] _awardTournamentPrize error: $e');
    }
  }



  // ─── Live Match Simulation (mock) ──────────────────────────────────────────

  void startLiveMatchSimulation(TournamentMatch match) {
    liveMatch.value = match;
    _matchSimTimer?.cancel();

    int tick = 0;
    _matchSimTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      tick++;
      final m = liveMatch.value;
      if (m == null) {
        timer.cancel();
        return;
      }

      // Randomly increment scores
      if (_rng.nextBool()) {
        m.player1Score += _rng.nextInt(50) + 10;
      } else {
        m.player2Score += _rng.nextInt(50) + 10;
      }
      liveMatch.refresh();

      // End after 30 ticks (~60 seconds)
      if (tick >= 30) {
        timer.cancel();
        final winnerId =
            m.player1Score >= m.player2Score ? m.player1Id : m.player2Id;
        if (winnerId != null && activeTournament.value != null) {
          recordMatchResult(
            tournamentId: activeTournament.value!.id,
            matchId: m.matchId,
            winnerId: winnerId,
            player1Score: m.player1Score,
            player2Score: m.player2Score,
          );
        }
        liveMatch.value = null;
      }
    });
  }

  void stopLiveMatchSimulation() {
    _matchSimTimer?.cancel();
    liveMatch.value = null;
  }

  // ─── Firestore Listener ────────────────────────────────────────────────────

  void _listenToTournament(String tournamentId) {
    _tournamentSub?.cancel();
    _tournamentSub = _db.docStream('Tournament', tournamentId).listen((data) {
      if (data != null) {
        activeTournament.value = _tournamentFromParse(tournamentId, data);
      }
    });
  }

  // ─── Mock Data ─────────────────────────────────────────────────────────────

  List<TournamentData> _buildMockTournaments() {
    final users = MockData.users.take(8).toList();
    final participants = users.asMap().entries.map((e) {
      return TournamentParticipant(
        uid: e.value.uid,
        displayName: e.value.displayName,
        avatar: e.value.avatar,
        seed: e.key + 1,
        wins: _rng.nextInt(3),
        losses: _rng.nextInt(2),
        totalScore: _rng.nextInt(5000) + 1000,
      );
    }).toList();

    final bracket = generateBracket(participants);

    // Simulate some completed matches
    for (final match in bracket.where((m) => m.round == 1)) {
      if (match.player1Id != null && match.player2Id != null) {
        match.player1Score = _rng.nextInt(3000) + 500;
        match.player2Score = _rng.nextInt(3000) + 500;
        match.winnerId = match.player1Score >= match.player2Score
            ? match.player1Id
            : match.player2Id;
        match.status = MatchStatus.completed;
        match.completedAt = DateTime.now().subtract(const Duration(hours: 2));
        _advanceWinner(
          TournamentData(
            id: 't1',
            name: '',
            description: '',
            prizePool: 0,
            entryFee: 0,
            maxParticipants: 8,
            category: '',
            status: TournamentStatus.live,
            startDate: DateTime.now(),
            endDate: DateTime.now(),
            participants: participants,
            bracket: bracket,
            currentRound: 2,
          ),
          match,
          match.winnerId!,
        );
      }
    }

    return [
      TournamentData(
        id: 't1',
        name: '🏆 Weekly PK Championship',
        description: 'Top PK battle hosts compete for the crown',
        prizePool: 500000,
        entryFee: 1000,
        maxParticipants: 8,
        category: 'PK Battle',
        status: TournamentStatus.live,
        startDate: DateTime.now().subtract(const Duration(hours: 3)),
        endDate: DateTime.now().add(const Duration(days: 7)),
        participants: participants,
        bracket: bracket,
        currentRound: 2,
      ),
      TournamentData(
        id: 't2',
        name: '🎵 Music Star Contest',
        description: 'Best music streamers battle for the top spot',
        prizePool: 300000,
        entryFee: 500,
        maxParticipants: 16,
        category: 'Music',
        status: TournamentStatus.registrationOpen,
        startDate: DateTime.now().add(const Duration(days: 2)),
        endDate: DateTime.now().add(const Duration(days: 9)),
        participants: participants.take(4).toList(),
        bracket: [],
        currentRound: 0,
      ),
      TournamentData(
        id: 't3',
        name: '💃 Dance Battle Royale',
        description: 'Show your moves and win big prizes',
        prizePool: 200000,
        entryFee: 300,
        maxParticipants: 16,
        category: 'Dance',
        status: TournamentStatus.upcoming,
        startDate: DateTime.now().add(const Duration(days: 5)),
        endDate: DateTime.now().add(const Duration(days: 12)),
        participants: [],
        bracket: [],
        currentRound: 0,
      ),
    ];
  }

  // ─── Serialization ─────────────────────────────────────────────────────────

  TournamentData _tournamentFromParse(
      String id, Map<String, dynamic> data) {
    final participantsList =
        List<Map<String, dynamic>>.from(data['participants'] as List? ?? []);
    final bracketList =
        List<Map<String, dynamic>>.from(data['bracket'] as List? ?? []);

    final participants =
        participantsList.map(TournamentParticipant.fromMap).toList();
    final bracket = bracketList.map(TournamentMatch.fromMap).toList();

    return TournamentData(
      id: id,
      name: (data['name'] as String?) ?? '',
      description: (data['description'] as String?) ?? '',
      prizePool: (data['prizePool'] as num?)?.toInt() ?? 0,
      entryFee: (data['entryFee'] as num?)?.toInt() ?? 0,
      maxParticipants: (data['maxParticipants'] as num?)?.toInt() ?? 16,
      category: (data['category'] as String?) ?? '',
      status: TournamentStatus.values.firstWhere(
        (s) => s.name == (data['status'] as String?),
        orElse: () => TournamentStatus.upcoming,
      ),
      startDate: data['startDate'] != null
          ? DateTime.parse(data['startDate'] as String)
          : DateTime.now(),
      endDate: data['endDate'] != null
          ? DateTime.parse(data['endDate'] as String)
          : DateTime.now().add(const Duration(days: 7)),
      participants: participants,
      bracket: bracket,
      currentRound: (data['currentRound'] as num?)?.toInt() ?? 1,
      winnerId: data['winnerId'] as String?,
    );
  }

  Map<String, dynamic> _tournamentToParse(TournamentData t) => {
        'name': t.name,
        'description': t.description,
        'prizePool': t.prizePool,
        'entryFee': t.entryFee,
        'maxParticipants': t.maxParticipants,
        'category': t.category,
        'status': t.status.name,
        'startDate': t.startDate.toIso8601String(),
        'endDate': t.endDate.toIso8601String(),
        'participants': t.participants.map((p) => p.toMap()).toList(),
        'bracket': t.bracket.map((m) => m.toMap()).toList(),
        'currentRound': t.currentRound,
        'winnerId': t.winnerId,
      };
}
