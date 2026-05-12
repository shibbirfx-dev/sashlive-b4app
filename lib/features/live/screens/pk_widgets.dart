// PK Battle Room ? Basic Tools & Advanced Widget Classes
// ignore_for_file: unused_element
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Basic Tools Sheet --------------------------------------------------------
/// The main Basic Tools bottom sheet ? SashLive style 6-tool grid
/// plus Rewards & Store section below
class PkBasicToolsSheet extends StatelessWidget {
  final bool isHost;
  final bool isMuted;
  final VoidCallback onMessage;
  final VoidCallback onSound;
  final VoidCallback onShare;
  final VoidCallback onReport;
  final VoidCallback onEffectMsg;
  final VoidCallback onMinimize;
  final VoidCallback onGift;
  final VoidCallback onTreasureBox;
  final VoidCallback? onLuckyBag;
  final bool treasureBoxAvailable;
  final int treasureBoxClaims;
  final int maxTreasureClaims;

  const PkBasicToolsSheet({
    super.key,
    required this.isHost,
    required this.isMuted,
    required this.onMessage,
    required this.onSound,
    required this.onShare,
    required this.onReport,
    required this.onEffectMsg,
    required this.onMinimize,
    required this.onGift,
    required this.onTreasureBox,
    this.onLuckyBag,
    required this.treasureBoxAvailable,
    required this.treasureBoxClaims,
    required this.maxTreasureClaims,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Text('🛠️', style: TextStyle(fontSize: 18)),
                SizedBox(width: 8),
                Text(
                  'Basic Tools',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 16),
          // -- 6-tool grid --------------------------------------------------
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              childAspectRatio: 1.15,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                PkBasicTool(
                  emoji: '??',
                  label: 'Message',
                  sublabel: 'Text Chat',
                  color: const Color(0xFF2575FC),
                  onTap: onMessage,
                ),
                PkBasicTool(
                  emoji: isMuted ? '??' : '??',
                  label: 'Sound',
                  sublabel: isMuted ? 'Muted' : 'Audio On',
                  color: isMuted ? AppColors.error : const Color(0xFF11998E),
                  onTap: onSound,
                  isActive: !isMuted,
                ),
                PkBasicTool(
                  emoji: '??',
                  label: 'Share',
                  sublabel: 'Social Reach',
                  color: const Color(0xFF9C27B0),
                  onTap: onShare,
                ),
                PkBasicTool(
                  emoji: '??',
                  label: 'Report',
                  sublabel: 'Safety',
                  color: AppColors.error,
                  onTap: onReport,
                ),
                PkBasicTool(
                  emoji: '?',
                  label: 'Effect & Msg',
                  sublabel: 'Visual Flair',
                  color: const Color(0xFFFF8C42),
                  onTap: onEffectMsg,
                ),
                PkBasicTool(
                  emoji: '??',
                  label: 'Minimize',
                  sublabel: 'Multi-task',
                  color: AppColors.grey,
                  onTap: onMinimize,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.border, height: 1),
          // -- Rewards & Store section ---------------------------------------
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                Text('🎁', style: TextStyle(fontSize: 14)),
                SizedBox(width: 6),
                Text(
                  'Rewards & Store',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: PkRewardStoreCard(
                    emoji: '??',
                    title: 'Treasure Box',
                    subtitle: treasureBoxAvailable
                        ? 'Tap to claim!'
                        : '$treasureBoxClaims/$maxTreasureClaims today',
                    gradient: AppColors.goldGradient,
                    isAvailable: treasureBoxAvailable,
                    onTap: () {
                      Navigator.of(context).pop();
                      onTreasureBox();
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PkRewardStoreCard(
                    emoji: '??',
                    title: 'Gift Gallery',
                    subtitle: 'Send gifts to support',
                    gradient: AppColors.primaryGradient,
                    isAvailable: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      onGift();
                    },
                  ),
                ),
                if (onLuckyBag != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: PkRewardStoreCard(
                      emoji: '??',
                      title: 'Lucky Bag',
                      subtitle: 'Drop coins for fans',
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                      ),
                      isAvailable: true,
                      onTap: () {
                        Navigator.of(context).pop();
                        onLuckyBag!();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          // -- VIP & Guardian strip ------------------------------------------
          const PkVipGuardianStrip(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// --- Basic Tool Cell ----------------------------------------------------------
class PkBasicTool extends StatelessWidget {
  final String emoji;
  final String label;
  final String sublabel;
  final Color color;
  final VoidCallback onTap;
  final bool isActive;

  const PkBasicTool({
    super.key,
    required this.emoji,
    required this.label,
    required this.sublabel,
    required this.color,
    required this.onTap,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isActive ? 0.12 : 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withValues(alpha: isActive ? 0.4 : 0.2),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: isActive ? AppColors.white : AppColors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sublabel,
              style: TextStyle(
                color: color.withValues(alpha: isActive ? 0.9 : 0.5),
                fontSize: 9,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// --- Reward Store Card --------------------------------------------------------
class PkRewardStoreCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final bool isAvailable;
  final VoidCallback onTap;

  const PkRewardStoreCard({
    super.key,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.isAvailable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          gradient: isAvailable ? gradient : null,
          color: isAvailable ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isAvailable ? Colors.transparent : AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: TextStyle(fontSize: isAvailable ? 22 : 18))
                .animate(onPlay: isAvailable ? (c) => c.repeat() : null)
                .scale(
                  duration: 700.ms,
                  begin: const Offset(0.9, 0.9),
                  end: const Offset(1.1, 1.1),
                )
                .then()
                .scale(
                  duration: 700.ms,
                  begin: const Offset(1.1, 1.1),
                  end: const Offset(0.9, 0.9),
                ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isAvailable ? Colors.white : AppColors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: isAvailable ? Colors.white70 : AppColors.grey,
                      fontSize: 9,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- VIP & Guardian Strip -----------------------------------------------------
class PkVipGuardianStrip extends StatelessWidget {
  const PkVipGuardianStrip({super.key});

  static const _supporters = [
    {
      'name': 'Luna Star',
      'avatar': 'https://i.pravatar.cc/150?img=5',
      'type': 'guardian',
    },
    {
      'name': 'Alex G.',
      'avatar': 'https://i.pravatar.cc/150?img=8',
      'type': 'vip',
    },
    {
      'name': 'Sofia',
      'avatar': 'https://i.pravatar.cc/150?img=9',
      'type': 'vip',
    },
    {
      'name': 'King Jay',
      'avatar': 'https://i.pravatar.cc/150?img=12',
      'type': 'guardian',
    },
    {
      'name': 'Mia Rose',
      'avatar': 'https://i.pravatar.cc/150?img=15',
      'type': 'vip',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('👑', style: TextStyle(fontSize: 14)),
              SizedBox(width: 6),
              Text(
                'VIP & Guardians',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Spacer(),
              Text(
                'Top Supporters',
                style: TextStyle(color: AppColors.grey, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _supporters.length,
              itemBuilder: (_, i) {
                final s = _supporters[i];
                final isGuardian = s['type'] == 'guardian';
                return Container(
                  width: 52,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isGuardian
                                    ? AppColors.coinGold
                                    : AppColors.primary,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isGuardian
                                          ? AppColors.coinGold
                                          : AppColors.primary)
                                      .withValues(alpha: 0.4),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: Image.network(
                                s['avatar']!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.card,
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.grey,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: isGuardian
                                    ? AppColors.coinGold
                                    : AppColors.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.surface,
                                  width: 1.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  isGuardian ? '??' : 'V',
                                  style: const TextStyle(
                                    fontSize: 7,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        s['name']!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- Report Sheet -------------------------------------------------------------
class PkReportSheet extends StatefulWidget {
  const PkReportSheet({super.key});

  @override
  State<PkReportSheet> createState() => _PkReportSheetState();
}

class _PkReportSheetState extends State<PkReportSheet> {
  int? _selectedReason;

  static const _reasons = [
    'Inappropriate content',
    'Harassment or bullying',
    'Spam or fake activity',
    'Nudity or sexual content',
    'Violence or dangerous acts',
    'Hate speech',
    'Cheating or fraud',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Text('🚩', style: TextStyle(fontSize: 18)),
                SizedBox(width: 8),
                Text(
                  'Report',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              'Help us keep the community safe. Select a reason:',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _reasons.length,
            itemBuilder: (_, i) => GestureDetector(
              onTap: () => setState(() => _selectedReason = i),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: BoxDecoration(
                  border: const Border(
                    bottom: BorderSide(color: AppColors.border, width: 0.5),
                  ),
                  color: _selectedReason == i
                      ? AppColors.error.withValues(alpha: 0.08)
                      : Colors.transparent,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _selectedReason == i
                              ? AppColors.error
                              : AppColors.border,
                          width: 2,
                        ),
                        color: _selectedReason == i
                            ? AppColors.error
                            : Colors.transparent,
                      ),
                      child: _selectedReason == i
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 12,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _reasons[i],
                      style: TextStyle(
                        color: _selectedReason == i
                            ? AppColors.white
                            : AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: _selectedReason == i
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: _selectedReason == null
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            '? Report submitted. Thank you for keeping the community safe.',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: _selectedReason != null
                      ? const LinearGradient(
                          colors: [AppColors.error, Color(0xFFFF6B6B)],
                        )
                      : null,
                  color: _selectedReason == null ? AppColors.surface : null,
                  borderRadius: BorderRadius.circular(14),
                  border: _selectedReason == null
                      ? Border.all(color: AppColors.border)
                      : null,
                ),
                child: Text(
                  'Submit Report',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color:
                        _selectedReason != null ? Colors.white : AppColors.grey,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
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

// --- Effect & Message Sheet ---------------------------------------------------
class PkEffectMsgSheet extends StatefulWidget {
  final Function(String text, String effect) onSend;
  const PkEffectMsgSheet({super.key, required this.onSend});

  @override
  State<PkEffectMsgSheet> createState() => _PkEffectMsgSheetState();
}

class _PkEffectMsgSheetState extends State<PkEffectMsgSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _textCtrl = TextEditingController();
  String _selectedEffect = '??';
  String _selectedFilter = 'none';

  static const _effects = [
    '??',
    '??',
    '?',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '?',
    '??',
    '??',
    '??',
    '??',
    '?',
    '??',
  ];

  static const _filters = [
    {'id': 'none', 'label': 'Normal', 'emoji': '?'},
    {'id': 'fire', 'label': 'Fire', 'emoji': '??'},
    {'id': 'rainbow', 'label': 'Rainbow', 'emoji': '??'},
    {'id': 'gold', 'label': 'Gold', 'emoji': '?'},
    {'id': 'neon', 'label': 'Neon', 'emoji': '??'},
    {'id': 'galaxy', 'label': 'Galaxy', 'emoji': '??'},
  ];

  static const _quickMessages = [
    'Go go go! ??',
    'You\'re amazing! ??',
    'Send gifts! ??',
    'Let\'s win this! ??',
    'I support you! ??',
    'Best PK ever! ??',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Text('✨', style: TextStyle(fontSize: 18)),
                SizedBox(width: 8),
                Text(
                  'Effect & Message',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabCtrl,
            indicatorColor: AppColors.primary,
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.grey,
            labelStyle:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            tabs: const [
              Tab(text: '?? Stickers'),
              Tab(text: '?? Filters'),
              Tab(text: '? Quick Msg'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildStickerTab(),
                _buildFilterTab(),
                _buildQuickMsgTab(),
              ],
            ),
          ),
          _buildSendBar(),
        ],
      ),
    );
  }

  Widget _buildStickerTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 8,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _effects.length,
      itemBuilder: (_, i) {
        final e = _effects[i];
        final isSelected = _selectedEffect == e;
        return GestureDetector(
          onTap: () => setState(() => _selectedEffect = e),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.2)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(e, style: const TextStyle(fontSize: 22)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterTab() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.4,
      ),
      itemCount: _filters.length,
      itemBuilder: (_, i) {
        final f = _filters[i];
        final isSelected = _selectedFilter == f['id'];
        return GestureDetector(
          onTap: () => setState(() => _selectedFilter = f['id']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(f['emoji']!, style: const TextStyle(fontSize: 24)),
                const SizedBox(height: 4),
                Text(
                  f['label']!,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickMsgTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _quickMessages.length,
      itemBuilder: (_, i) {
        final msg = _quickMessages[i];
        return GestureDetector(
          onTap: () => widget.onSend(msg, _selectedEffect),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Text(_selectedEffect, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Icon(
                  Icons.send_rounded,
                  color: AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSendBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Text(_selectedEffect, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: _textCtrl,
                style: const TextStyle(color: AppColors.white, fontSize: 13),
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: TextStyle(color: AppColors.grey, fontSize: 13),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              if (_textCtrl.text.trim().isNotEmpty) {
                widget.onSend(_textCtrl.text.trim(), _selectedEffect);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                shape: BoxShape.circle,
              ),
              child:
                  const Icon(Icons.send_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// --- PK Rules Sheet -----------------------------------------------------------
class PkRulesSheet extends StatelessWidget {
  const PkRulesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Text('⚔️', style: TextStyle(fontSize: 20)),
                SizedBox(width: 8),
                Text(
                  'PK Battle Rules',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _RuleSection(
                    title: '⚔️ How PK Works',
                    items: [
                      'Two hosts face off in a split-screen battle',
                      'Battle lasts 3–5 minutes (default 5 min)',
                      'Winner is determined by total gift points received',
                      'Each side\'s audience supports their host with gifts',
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _RuleSection(
                    title: '🏆 Winning',
                    items: [
                      'Host with the most points at time-up wins',
                      'Winner receives a visibility boost on the platform',
                      'Winner\'s rank increases by up to 3 positions',
                      'Winner earns 70% of all gift values as diamonds',
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _RuleSection(
                    title: '😅 Punishment',
                    items: [
                      'Loser performs a 3-minute punishment task',
                      'Punishment is set by the winner before the battle',
                      'Common punishments: sing a song, do push-ups, etc.',
                      'Viewers can vote on the punishment type',
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _RuleSection(
                    title: '🎁 Rewards & Points',
                    items: [
                      '1 coin = 1 point for the host\'s PK score',
                      'Legendary gifts give 2× bonus points',
                      'VIP viewers\' gifts count for 1.1× points',
                      'Guardians\' gifts count for 1.2× points',
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _RuleSection(
                    title: '📋 General Rules',
                    items: [
                      'Both hosts must agree before a PK starts',
                      'Hosts can decline PK challenges at any time',
                      'Inappropriate behavior results in immediate ban',
                      'PK results are final and cannot be disputed',
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: AppColors.pkGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Text('💡', style: TextStyle(fontSize: 20)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Tip: Send gifts early to build momentum and encourage your host!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuleSection extends StatelessWidget {
  final String title;
  final List<String> items;
  const _RuleSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(top: 6, right: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// --- Host More Sheet ----------------------------------------------------------
class PkHostMoreSheet extends StatelessWidget {
  final bool isPinnedMsgVisible;
  final bool isPollVisible;
  final VoidCallback onPinMsg;
  final VoidCallback onPoll;
  final VoidCallback onKickViewer;
  final VoidCallback onMuteAll;
  final VoidCallback onEndPk;

  const PkHostMoreSheet({
    super.key,
    required this.isPinnedMsgVisible,
    required this.isPollVisible,
    required this.onPinMsg,
    required this.onPoll,
    required this.onKickViewer,
    required this.onMuteAll,
    required this.onEndPk,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF111111),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                Text(
                  '?',
                  style: TextStyle(fontSize: 20, color: AppColors.white),
                ),
                SizedBox(width: 8),
                Text(
                  'Host Controls',
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.border, height: 1),
          const SizedBox(height: 8),
          // Tools grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              childAspectRatio: 0.9,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              children: [
                _MoreTool(
                  emoji: '??',
                  label: isPinnedMsgVisible ? 'Unpin Msg' : 'Pin Msg',
                  color: AppColors.primary,
                  onTap: onPinMsg,
                ),
                _MoreTool(
                  emoji: '??',
                  label: isPollVisible ? 'Hide Poll' : 'Start Poll',
                  color: AppColors.pkBlue,
                  onTap: onPoll,
                ),
                _MoreTool(
                  emoji: '??',
                  label: 'Kick Viewer',
                  color: AppColors.error,
                  onTap: onKickViewer,
                ),
                _MoreTool(
                  emoji: '??',
                  label: 'Mute All',
                  color: AppColors.warning,
                  onTap: onMuteAll,
                ),
                _MoreTool(
                  emoji: '??',
                  label: 'Gift Goals',
                  color: AppColors.giftPink,
                  onTap: () => Navigator.of(context).pop(),
                ),
                _MoreTool(
                  emoji: '??',
                  label: 'Announce',
                  color: AppColors.coinGold,
                  onTap: () => Navigator.of(context).pop(),
                ),
                _MoreTool(
                  emoji: '??',
                  label: 'Room Theme',
                  color: const Color(0xFF9C27B0),
                  onTap: () => Navigator.of(context).pop(),
                ),
                _MoreTool(
                  emoji: '??',
                  label: 'End PK',
                  color: AppColors.error,
                  onTap: onEndPk,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _MoreTool extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _MoreTool({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
