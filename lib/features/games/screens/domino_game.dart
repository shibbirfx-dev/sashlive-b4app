import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

class DominoGame extends StatefulWidget {
  const DominoGame({super.key});

  @override
  State<DominoGame> createState() => _DominoGameState();
}

class _DominoGameState extends State<DominoGame> {
  final GamesController controller = Get.find<GamesController>();
  List<List<int>> _playerTiles = [];
  List<List<int>> _boardTiles = [];
  int _leftEnd = 0;
  int _rightEnd = 0;
  bool _gameStarted = false;
  String _message = 'Press Start to play!';
  int _botTiles = 7;

  void _startGame() {
    final allTiles = <List<int>>[];
    for (int i = 0; i <= 6; i++) {
      for (int j = i; j <= 6; j++) {
        allTiles.add([i, j]);
      }
    }
    allTiles.shuffle();
    setState(() {
      _playerTiles = allTiles.take(7).toList();
      _boardTiles = [allTiles[7]];
      _leftEnd = allTiles[7][0];
      _rightEnd = allTiles[7][1];
      _botTiles = 7;
      _gameStarted = true;
      _message = 'Your turn! Play a matching tile.';
    });
  }

  void _playTile(int index) {
    final tile = _playerTiles[index];
    bool played = false;
    if (tile[0] == _leftEnd || tile[1] == _leftEnd) {
      setState(() {
        _boardTiles.insert(0, tile);
        _leftEnd = tile[0] == _leftEnd ? tile[1] : tile[0];
        _playerTiles.removeAt(index);
        played = true;
      });
    } else if (tile[0] == _rightEnd || tile[1] == _rightEnd) {
      setState(() {
        _boardTiles.add(tile);
        _rightEnd = tile[0] == _rightEnd ? tile[1] : tile[0];
        _playerTiles.removeAt(index);
        played = true;
      });
    }
    if (!played) {
      Get.snackbar(
        'Invalid!',
        'Tile must match an end',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
      );
      return;
    }
    if (_playerTiles.isEmpty) {
      _showWinDialog();
      return;
    }
    // Bot plays
    Future.delayed(const Duration(milliseconds: 600), () {
      setState(() {
        _botTiles = max(0, _botTiles - 1);
        _message = 'Your turn!';
        if (_botTiles == 0) _showLoseDialog();
      });
    });
  }

  void _showWinDialog() => Get.dialog(
        AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('🏆 You Win!',
              style: TextStyle(color: AppColors.white)),
          content: const Text(
            'You played all your tiles!',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back();
                _startGame();
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Play Again'),
            ),
          ],
        ),
      );

  void _showLoseDialog() => Get.dialog(
        AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            '😔 Bot Wins!',
            style: TextStyle(color: AppColors.white),
          ),
          content: const Text(
            'The bot played all its tiles!',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back();
                _startGame();
              },
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A3A1A),
      appBar: AppBar(
        title: const Text('Domino'),
        backgroundColor: Colors.transparent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Obx(
              () => Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.coinGold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${controller.gameBalance.value}',
                    style: const TextStyle(
                      color: AppColors.coinGold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Bot info
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.white54,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'Bot: $_botTiles tiles',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          // Board
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _gameStarted
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _boardTiles
                            .map((tile) => _DominoTile(a: tile[0], b: tile[1]))
                            .toList(),
                      ),
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🁣', style: TextStyle(fontSize: 64)),
                          const SizedBox(height: 12),
                          Text(
                            _message,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),

          // Message
          if (_gameStarted)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                _message,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),

          // Player tiles
          Container(
            height: 100,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.black.withValues(alpha: 0.3),
            child: _gameStarted
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _playerTiles.length,
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => _playTile(i),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _DominoTile(
                          a: _playerTiles[i][0],
                          b: _playerTiles[i][1],
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: ElevatedButton(
                      onPressed: _startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                      ),
                      child: const Text(
                        'Start Game',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DominoTile extends StatelessWidget {
  final int a, b;
  const _DominoTile({required this.a, required this.b});

  @override
  Widget build(BuildContext context) => Container(
        width: 44,
        height: 80,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.grey.shade400),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.2), blurRadius: 3),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(_dots(a), style: const TextStyle(fontSize: 16)),
            Container(height: 1, color: Colors.grey.shade400),
            Text(_dots(b), style: const TextStyle(fontSize: 16)),
          ],
        ),
      );

  String _dots(int n) {
    const dots = ['⬜', '⚀', '⚁', '⚂', '⚃', '⚄', '⚅'];
    return dots[n];
  }
}
