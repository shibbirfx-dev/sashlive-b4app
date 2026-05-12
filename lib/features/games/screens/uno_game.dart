import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/games_controller.dart';

class UnoGame extends StatefulWidget {
  const UnoGame({super.key});

  @override
  State<UnoGame> createState() => _UnoGameState();
}

class _UnoGameState extends State<UnoGame> {
  final GamesController controller = Get.find<GamesController>();
  final Random _random = Random();

  final List<Color> _cardColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
  ];
  final List<String> _cardValues = [
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    'Skip',
    'Reverse',
    '+2',
  ];

  List<Map<String, dynamic>> _playerHand = [];
  Map<String, dynamic>? _topCard;
  int _botCards = 7;
  bool _gameStarted = false;
  String _gameMessage = 'Press Start to play!';

  void _startGame() {
    setState(() {
      _playerHand = List.generate(7, (_) => _randomCard());
      _topCard = _randomCard();
      _gameStarted = true;
      _gameMessage = 'Your turn! Play a matching card.';
    });
  }

  Map<String, dynamic> _randomCard() => {
        'color': _cardColors[_random.nextInt(_cardColors.length)],
        'value': _cardValues[_random.nextInt(_cardValues.length)],
      };

  void _playCard(int index) {
    final card = _playerHand[index];
    if (card['color'] == _topCard!['color'] ||
        card['value'] == _topCard!['value']) {
      setState(() {
        _topCard = card;
        _playerHand.removeAt(index);
        _gameMessage = 'Good play! Bot\'s turn...';
        if (_playerHand.isEmpty) {
          _showWinDialog();
          return;
        }
        // Bot plays
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() {
            _botCards = max(0, _botCards - 1);
            _gameMessage = 'Your turn!';
            if (_botCards == 0) _showLoseDialog();
          });
        });
      });
    } else {
      Get.snackbar(
        'Invalid!',
        'Card must match color or value',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
      );
    }
  }

  void _drawCard() {
    setState(() {
      _playerHand.add(_randomCard());
      _gameMessage = 'Drew a card. Bot\'s turn...';
    });
  }

  void _showWinDialog() => Get.dialog(
        AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text(
            '🎉 UNO! You Win!',
            style: TextStyle(color: AppColors.white),
          ),
          content: const Text(
            'You played all your cards!',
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
            'The bot played all its cards first!',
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
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text('UNO'),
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
          // Bot hand
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.smart_toy_rounded,
                  color: Colors.white54,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Bot: $_botCards cards',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(width: 12),
                ...List.generate(
                  min(_botCards, 7),
                  (_) => Container(
                    width: 28,
                    height: 40,
                    margin: const EdgeInsets.only(right: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade800,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Center(
                      child: Text(
                        'UNO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Game area
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _gameMessage,
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  if (_topCard != null) ...[
                    const Text(
                      'Top Card',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    _UnoCard(
                      color: _topCard!['color'] as Color,
                      value: _topCard!['value'] as String,
                      size: 80,
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_gameStarted)
                    GestureDetector(
                      onTap: _drawCard,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade800,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Draw Card',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Player hand
          Container(
            height: 120,
            padding: const EdgeInsets.symmetric(vertical: 12),
            color: Colors.black.withValues(alpha: 0.3),
            child: _gameStarted
                ? ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _playerHand.length,
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => _playCard(i),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: _UnoCard(
                          color: _playerHand[i]['color'] as Color,
                          value: _playerHand[i]['value'] as String,
                          size: 60,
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

class _UnoCard extends StatelessWidget {
  final Color color;
  final String value;
  final double size;
  const _UnoCard({
    required this.color,
    required this.value,
    required this.size,
  });

  @override
  Widget build(BuildContext context) => Container(
        width: size * 0.7,
        height: size,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.1),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 6),
          ],
        ),
        child: Center(
          child: Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.22,
              fontWeight: FontWeight.w900,
              shadows: const [
                Shadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
          ),
        ),
      );
}
