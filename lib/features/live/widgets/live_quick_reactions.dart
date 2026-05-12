import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sashlive/core/theme/app_colors.dart';

/// SashLive-style Quick Reactions  floating emoji reactions during live
class LiveQuickReactions extends StatelessWidget {
  final Function(String reaction) onReact;

  const LiveQuickReactions({super.key, required this.onReact});

  static const _reactions = [
    {'emoji': '??', 'label': 'Love'},
    {'emoji': '??', 'label': 'Fire'},
    {'emoji': '??', 'label': 'LOL'},
    {'emoji': '??', 'label': 'Clap'},
    {'emoji': '??', 'label': 'Wow'},
    {'emoji': '??', 'label': '100'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _reactions.asMap().entries.map((entry) {
          final i = entry.key;
          final r = entry.value;
          return GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onReact(r['emoji']!);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(r['emoji']!, style: const TextStyle(fontSize: 22))
                  .animate(delay: Duration(milliseconds: i * 50))
                  .scale(duration: 200.ms, curve: Curves.elasticOut),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Floating reaction animation  emoji floats up and fades
class FloatingReaction extends StatefulWidget {
  final String emoji;
  final double xOffset;

  const FloatingReaction(
      {super.key, required this.emoji, required this.xOffset,});

  @override
  State<FloatingReaction> createState() => _FloatingReactionState();
}

class _FloatingReactionState extends State<FloatingReaction>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _slide;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000),);
    _opacity = Tween<double>(begin: 1, end: 0).animate(
        CurvedAnimation(parent: _ctrl, curve: const Interval(0.5, 1.0)),);
    _slide = Tween<double>(begin: 0, end: -120)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _scale = TweenSequence([
      TweenSequenceItem(tween: Tween<double>(begin: 0.5, end: 1.2), weight: 20),
      TweenSequenceItem(tween: Tween<double>(begin: 1.2, end: 1.0), weight: 10),
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.0), weight: 70),
    ]).animate(_ctrl);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Transform.translate(
        offset: Offset(widget.xOffset, _slide.value),
        child: Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Text(widget.emoji, style: const TextStyle(fontSize: 28)),
          ),
        ),
      ),
    );
  }
}

/// Live Room Interaction Bar  bottom quick actions
class LiveInteractionBar extends StatelessWidget {
  final bool isHost;
  final VoidCallback onGift;
  final VoidCallback onReact;
  final VoidCallback onShare;
  final VoidCallback onMore;
  final VoidCallback? onPk;

  const LiveInteractionBar({
    super.key,
    required this.isHost,
    required this.onGift,
    required this.onReact,
    required this.onShare,
    required this.onMore,
    this.onPk,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _ActionBtn(
            emoji: '??',
            label: 'Gift',
            onTap: onGift,
            gradient: AppColors.primaryGradient,),
        _ActionBtn(emoji: '??', label: 'React', onTap: onReact),
        _ActionBtn(emoji: '??', label: 'Share', onTap: onShare),
        if (!isHost && onPk != null)
          _ActionBtn(emoji: '??', label: 'PK', onTap: onPk!),
        _ActionBtn(emoji: '?', label: 'More', onTap: onMore),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  final LinearGradient? gradient;

  const _ActionBtn(
      {required this.emoji,
      required this.label,
      required this.onTap,
      this.gradient,});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: gradient,
              color:
                  gradient == null ? Colors.black.withValues(alpha: 0.5) : null,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 20)),),
          ),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 9),),
        ],
      ),
    );
  }
}

