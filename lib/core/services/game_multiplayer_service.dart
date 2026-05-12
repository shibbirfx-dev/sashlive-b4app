import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'parse_repository.dart';

/// Real-time multiplayer game service using Parse
/// Handles: room creation, player matchmaking, game state sync
class GameMultiplayerService extends GetxService {
  ParseRepository get _parseRepo => ParseRepository.to;

  // Active game rooms cache
  final RxList<Map<String, dynamic>> activeRooms = <Map<String, dynamic>>[].obs;
  StreamSubscription? _roomsSubscription;

  @override
  void onInit() {
    super.onInit();
    _startListeningToRooms();
  }

  @override
  void onClose() {
    _roomsSubscription?.cancel();
    super.onClose();
  }

  /// Create a new game room
  Future<String?> createGameRoom({
    required String gameId,
    required String gameName,
    required int maxPlayers,
    Map<String, dynamic>? customData,
  }) async {
    try {
      final authCtrl = Get.find<dynamic>(tag: 'authController');
      final user = authCtrl.currentUser.value;
      if (user == null) return null;

      final roomId = await _parseRepo.create('game_rooms', {
        'gameId': gameId,
        'gameName': gameName,
        'hostId': user.uid,
        'hostName': user.displayName ?? 'Player',
        'maxPlayers': maxPlayers,
        'currentPlayers': 1,
        'players': [
          {
            'uid': user.uid,
            'name': user.displayName ?? 'Player',
            'photoURL': user.photoURL ?? '',
            'joinedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
            'score': 0,
            'isReady': true,
          }
        ],
        'status': 'waiting', // waiting, playing, finished
        'winnerId': null,
        'gameData': customData ?? {},
        'createdAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'startedAt': null,
        'endedAt': null,
      });

      debugPrint('[GameMultiplayer] Room created: $roomId');
      return roomId;
    } catch (e) {
      debugPrint('[GameMultiplayer] Error creating room: $e');
      return null;
    }
  }

  /// Join an existing game room
  Future<bool> joinRoom(String roomId) async {
    try {
      final authCtrl = Get.find<dynamic>(tag: 'authController');
      final user = authCtrl.currentUser.value;
      if (user == null) return false;

      final roomData = await _parseRepo.getDoc('game_rooms', roomId);
      if (roomData == null) {
        Get.snackbar('Error', 'Game room not found');
        return false;
      }

      final players = List<Map<String, dynamic>>.from(roomData['players'] as Iterable? ?? []);
      final maxPlayers = roomData['maxPlayers'] as int? ?? 2;

      if (players.length >= maxPlayers) {
        Get.snackbar('Room Full', 'This game room is already full');
        return false;
      }

      if (roomData['status'] != 'waiting') {
        Get.snackbar('Game Started', 'This game has already started');
        return false;
      }

      // Check if already in room
      if (players.any((p) => p['uid'] == user.uid)) {
        Get.snackbar('Already Joined', 'You are already in this room');
        return true;
      }

      players.add({
        'uid': user.uid,
        'name': user.displayName ?? 'Player',
        'photoURL': user.photoURL ?? '',
        'joinedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'score': 0,
        'isReady': false,
      });

      await _parseRepo.updateDoc('game_rooms', roomId, {
        'players': players,
        'currentPlayers': players.length,
      });

      debugPrint('[GameMultiplayer] Joined room: $roomId');
      return true;
    } catch (e) {
      debugPrint('[GameMultiplayer] Error joining room: $e');
      return false;
    }
  }

  /// Leave a game room
  Future<void> leaveRoom(String roomId) async {
    try {
      final authCtrl = Get.find<dynamic>(tag: 'authController');
      final user = authCtrl.currentUser.value;
      if (user == null) return;

      final roomData = await _parseRepo.getDoc('game_rooms', roomId);
      if (roomData == null) return;

      final players = List<Map<String, dynamic>>.from(roomData['players'] as Iterable? ?? []);

      players.removeWhere((p) => p['uid'] == user.uid);

      await _parseRepo.updateDoc('game_rooms', roomId, {
        'players': players,
        'currentPlayers': players.length,
      });

      debugPrint('[GameMultiplayer] Left room: $roomId');
    } catch (e) {
      debugPrint('[GameMultiplayer] Error leaving room: $e');
    }
  }

  /// Update player ready status
  Future<void> setPlayerReady(String roomId, bool isReady) async {
    try {
      final authCtrl = Get.find<dynamic>(tag: 'authController');
      final user = authCtrl.currentUser.value;
      if (user == null) return;

      final roomData = await _parseRepo.getDoc('game_rooms', roomId);
      if (roomData == null) return;

      final players = List<Map<String, dynamic>>.from(roomData['players'] as Iterable? ?? []);

      for (final player in players) {
        if (player['uid'] == user.uid) {
          player['isReady'] = isReady;
          break;
        }
      }

      await _parseRepo.updateDoc('game_rooms', roomId, {'players': players});
    } catch (e) {
      debugPrint('[GameMultiplayer] Error setting ready: $e');
    }
  }

  /// Update game state (score, position, etc.)
  Future<void> updateGameState(
      String roomId, Map<String, dynamic> state,) async {
    try {
      await _parseRepo.updateDoc('game_rooms', roomId, {
        'gameData': state,
        'lastUpdate': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });
    } catch (e) {
      debugPrint('[GameMultiplayer] Error updating game state: $e');
    }
  }

  /// Update player score
  Future<void> updateScore(String roomId, String playerId, int score) async {
    try {
      final roomData = await _parseRepo.getDoc('game_rooms', roomId);
      if (roomData == null) return;

      final players = List<Map<String, dynamic>>.from(roomData['players'] as Iterable? ?? []);

      for (final player in players) {
        if (player['uid'] == playerId) {
          player['score'] = score;
          break;
        }
      }

      await _parseRepo.updateDoc('game_rooms', roomId, {'players': players});
    } catch (e) {
      debugPrint('[GameMultiplayer] Error updating score: $e');
    }
  }

  /// Start the game (host only)
  Future<bool> startGame(String roomId) async {
    try {
      final roomData = await _parseRepo.getDoc('game_rooms', roomId);
      if (roomData == null) return false;

      final players = List<Map<String, dynamic>>.from(roomData['players'] as Iterable? ?? []);

      // Check all players ready
      final allReady = players.every((p) => p['isReady'] == true);
      if (!allReady) {
        Get.snackbar('Not Ready', 'All players must be ready to start');
        return false;
      }

      await _parseRepo.updateDoc('game_rooms', roomId, {
        'status': 'playing',
        'startedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });

      debugPrint('[GameMultiplayer] Game started: $roomId');
      return true;
    } catch (e) {
      debugPrint('[GameMultiplayer] Error starting game: $e');
      return false;
    }
  }

  /// End the game and declare winner
  Future<void> endGame(String roomId, String? winnerId) async {
    try {
      await _parseRepo.updateDoc('game_rooms', roomId, {
        'status': 'finished',
        'endedAt': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        'winnerId': winnerId,
      });

      // Update leaderboard
      if (winnerId != null) {
        await _updateLeaderboard(roomId, winnerId);
      }

      debugPrint('[GameMultiplayer] Game ended: $roomId, Winner: $winnerId');
    } catch (e) {
      debugPrint('[GameMultiplayer] Error ending game: $e');
    }
  }

  /// Update global leaderboard
  Future<void> _updateLeaderboard(String roomId, String winnerId) async {
    try {
      final roomData = await _parseRepo.getDoc('game_rooms', roomId);
      if (roomData == null) return;

      final gameId = roomData['gameId'] as String;
      final gameName = roomData['gameName'] as String;

      // Update winner's stats (sequential)
      final leaderboardId = '${gameId}_$winnerId';
      final entry = await _parseRepo.getDoc('game_leaderboards', leaderboardId);
      
      if (entry != null) {
        await _parseRepo.updateDoc('game_leaderboards', leaderboardId, {
          'wins': (entry['wins'] as int? ?? 0) + 1,
          'lastWin': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        });
      } else {
        await _parseRepo.setDoc('game_leaderboards', leaderboardId, {
          'userId': winnerId,
          'gameId': gameId,
          'gameName': gameName,
          'wins': 1,
          'lastWin': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
        }, merge: false);
      }

      // Update global leaderboard
      await _parseRepo.create('global_leaderboard', {
        'userId': winnerId,
        'gameId': gameId,
        'gameName': gameName,
        'roomId': roomId,
        'timestamp': {'__type': 'Date', 'iso': DateTime.now().toIso8601String()},
      });
    } catch (e) {
      debugPrint('[GameMultiplayer] Error updating leaderboard: $e');
    }
  }

  /// Get game room stream for real-time updates
  Stream<List<Map<String, dynamic>>> gameRoomStream(String roomId) =>
      _parseRepo.collectionStream('game_rooms', where: [['objectId', '==', roomId]]);

  /// Get active rooms stream
  Stream<List<Map<String, dynamic>>> get activeRoomsStream => _parseRepo
      .collectionStream(
        'game_rooms',
        where: [['status', '==', 'waiting']],
        orderBy: 'createdAt',
        descending: true,
        limit: 50,
      );

  /// Start listening to active rooms
  void _startListeningToRooms() {
    _roomsSubscription = activeRoomsStream.listen((docs) {
      activeRooms.value = docs.map((d) => {...d, 'id': d['objectId']}).toList();
    });
  }

  /// Get leaderboard for a specific game
  Stream<List<Map<String, dynamic>>> gameLeaderboardStream(String gameId) => _parseRepo
      .collectionStream(
        'game_leaderboards',
        where: [['gameId', '==', gameId]],
        orderBy: 'wins',
        descending: true,
        limit: 100,
      );

  /// Get global leaderboard (all games)
  Stream<List<Map<String, dynamic>>> get globalLeaderboardStream => _parseRepo
      .collectionStream(
        'global_leaderboard',
        orderBy: 'timestamp',
        descending: true,
        limit: 100,
      );
}
