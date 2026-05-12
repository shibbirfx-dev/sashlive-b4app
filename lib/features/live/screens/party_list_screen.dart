import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/shimmer_loading.dart';
import 'package:sashlive/features/live/controllers/live_controller.dart';

// ─── Category meta ────────────────────────────────────────────────────────────
const _kCatMeta = <String, Map<String, dynamic>>{
  'Chatting': {'emoji': '😎', 'color': Color(0xFFFF9800)},
  'Gaming': {'emoji': '🎮', 'color': Color(0xFF4CAF50)},
  'Esports': {'emoji': '🎮', 'color': Color(0xFF2196F3)},
  'Singing': {'emoji': '🎤', 'color': Color(0xFF9C27B0)},
  'Dancing': {'emoji': '💃', 'color': Color(0xFFE91E63)},
  'Music': {'emoji': '🎵', 'color': Color(0xFFFF5722)},
  'Fitness': {'emoji': '💪', 'color': Color(0xFF00BCD4)},
  'Art': {'emoji': '🎨', 'color': Color(0xFFFFD700)},
};

// ─── Region badge colours ─────────────────────────────────────────────────────
const _kRegionColors = [
  Color(0xFFFF4D8D),
  Color(0xFF9C27B0),
  Color(0xFF2575FC),
  Color(0xFF11998E),
  Color(0xFFFF8C42),
];

// ─── Country flag helper ──────────────────────────────────────────────────────
String _partyFlag(String code) {
  const m = {
    'VN': '🇻🇳',
    'PH': '🇵🇭',
    'ID': '🇮🇩',
    'TH': '🇹🇭',
    'MY': '🇲🇾',
    'US': '🇺🇸',
    'UK': '🇬🇧',
    'IN': '🇮🇳',
    'KR': '🇰🇷',
    'JP': '🇯🇵',
    'BR': '🇧🇷',
    'SA': '🇸🇦',
    'EG': '🇪🇬',
    'TR': '🇹🇷',
    'BD': '🇧🇩',
    'MX': '🇲🇽',
    'NG': '🇳🇬',
  };
  return m[code] ?? '🌐';
}

// ─── Number formatter ─────────────────────────────────────────────────────────
String _partyFmt(int n) {
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
  return n.toString();
}

// ─── Party List Screen ────────────────────────────────────────────────────────
/// Browse screen for Party / Audio rooms — shown on the Party tab.
/// Matches the Poppo Live "Party" list UI from the reference image.
class PartyListScreen extends StatefulWidget {
  const PartyListScreen({super.key});
  @override
  State<PartyListScreen> createState() => _PartyListScreenState();
}

class _PartyListScreenState extends State<PartyListScreen>
    with SingleTickerProviderStateMixin {
  // "Following | Popular | Party" top tabs
  final RxInt _tabIdx = 1.obs; // default: Popular

  final LiveController _liveCtrl = Get.find<LiveController>();

  // All party/audio rooms sorted by score
  List<LiveModel> get _partyRooms {
    final all = List<LiveModel>.from(_liveCtrl.liveStreamsList);
    // Filter to party-type rooms
    final party = all
        .where((l) =>
            l.type == LiveType.audioRoom ||
            l.type == LiveType.videoRoom ||
            l.tags.any((t) =>
                t.toLowerCase().contains('party') ||
                t.toLowerCase().contains('chat')))
        .toList();
    // If not enough, include all
    final list = party.isNotEmpty ? party : all;
    list.sort((a, b) {
      final sA = a.totalGifts * 2 + a.viewerCount;
      final sB = b.totalGifts * 2 + b.viewerCount;
      return sB.compareTo(sA);
    });
    return list;
  }

  List<LiveModel> get _filteredRooms {
    final rooms = _partyRooms;
    switch (_tabIdx.value) {
      case 0: // Following
        return rooms.take(5).toList();
      case 2: // Party (strict filter)
        return rooms
            .where((l) =>
                l.type == LiveType.audioRoom || l.type == LiveType.videoRoom)
            .toList();
      default: // Popular
        return rooms;
    }
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await _liveCtrl.refreshLives();
  }

  @override
  void initState() {
    super.initState();
    _liveCtrl.loadLiveStreams(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // light grey bg like reference
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Colors.white,
        strokeWidth: 2.5,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // ── Sticky header ─────────────────────────────────────────────
            SliverPersistentHeader(
              pinned: true,
              delegate: _PartyHeaderDelegate(tabIdx: _tabIdx),
            ),

            // ── Room list ─────────────────────────────────────────────────
            Obx(() {
              if (_liveCtrl.isLoadingStreams.value &&
                  _liveCtrl.liveStreamsList.isEmpty) {
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: ShimmerLoading(
                          width: double.infinity,
                          height: 90,
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      childCount: 6,
                    ),
                  ),
                );
              }

              final rooms = _filteredRooms;

              if (rooms.isEmpty && !_liveCtrl.isLoadingStreams.value) {
                return SliverToBoxAdapter(
                  child: _PartyEmptyState(tabIdx: _tabIdx.value),
                );
              }

              // Build items list with promo banner injected after every 4 cards
              final items = <dynamic>[];
              for (var i = 0; i < rooms.length; i++) {
                items.add(rooms[i]);
                if ((i + 1) % 4 == 0 && i + 1 < rooms.length) {
                  items.add('promo');
                }
              }

              // Pre-build O(n) rank map: items[i] → room rank (0-based)
              final rankMap = <int, int>{};
              var rankCounter = 0;
              for (var i = 0; i < items.length; i++) {
                if (items[i] is LiveModel) rankMap[i] = rankCounter++;
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, idx) {
                      final item = items[idx];
                      if (item == 'promo') return const _PartyPromoBanner();
                      final live = item as LiveModel;
                      return _PartyRoomCard(
                        live: live,
                        rank: rankMap[idx]!,
                      );
                    },
                    childCount: items.length,
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

// ─── Sticky Header Delegate ───────────────────────────────────────────────────
class _PartyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final RxInt tabIdx;
  const _PartyHeaderDelegate({required this.tabIdx});

  @override
  double get minExtent =>
      kToolbarHeight +
      MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.first,
      ).padding.top;

  @override
  double get maxExtent => minExtent;

  @override
  bool shouldRebuild(_PartyHeaderDelegate old) => false;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: top),
          _PartyTopBar(tabIdx: tabIdx),
        ],
      ),
    );
  }
}

// ─── Top Bar: tabs + search + trophy ─────────────────────────────────────────
class _PartyTopBar extends StatelessWidget {
  final RxInt tabIdx;
  const _PartyTopBar({required this.tabIdx});

  static const _tabs = ['Following', 'Popular', 'Party'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kToolbarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            // Tab labels
            Expanded(
              child: Obx(
                () => Row(
                  children: List.generate(_tabs.length, (i) {
                    final active = tabIdx.value == i;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        tabIdx.value = i;
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _tabs[i],
                              style: TextStyle(
                                color: active
                                    ? const Color(0xFF1A1A1A)
                                    : const Color(0xFF999999),
                                fontSize: active ? 17 : 14,
                                fontWeight:
                                    active ? FontWeight.w800 : FontWeight.w400,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: active ? 20 : 0,
                              height: 3,
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFF1A1A1A)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
            // Search
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.search),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.search_rounded,
                  color: Color(0xFF333333),
                  size: 22,
                ),
              ),
            ),
            // Trophy
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.ranking),
              child: Container(
                width: 34,
                height: 34,
                margin: const EdgeInsets.only(right: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Party Room Card ──────────────────────────────────────────────────────────
/// White card matching the Poppo Live reference image exactly:
/// - Square thumbnail left (with optional "First Recharge" badge)
/// - Host name + flag emojis
/// - Category badge (emoji + label)
/// - Stacked viewer avatars + count
/// - Bar chart + viewer count (right)
/// - Optional "Region No.X" pink badge (top-right)
/// - Orange "PARTY" pill button (bottom-right)
class _PartyRoomCard extends StatelessWidget {
  final LiveModel live;
  final int rank; // 0-based rank for region badge logic

  const _PartyRoomCard({required this.live, required this.rank});

  String get _category {
    if (live.tags.isNotEmpty) return live.tags.first;
    switch (live.type) {
      case LiveType.audioRoom:
        return 'Chatting';
      case LiveType.videoRoom:
        return 'Chatting';
      default:
        return 'Chatting';
    }
  }

  Map<String, dynamic> get _catMeta =>
      _kCatMeta[_category] ?? {'emoji': '😎', 'color': const Color(0xFFFF9800)};

  // Show "Region No.X" badge on every 4th card (rank 3, 7, 11…)
  bool get _showRegionBadge => rank > 0 && (rank + 1) % 4 == 0;
  int get _regionNo => (rank ~/ 4) + 1;
  Color get _regionColor => _kRegionColors[_regionNo % _kRegionColors.length];

  // Show "First Recharge" badge on cards with low gift count
  bool get _showFirstRecharge => live.totalGifts < 5000;

  @override
  Widget build(BuildContext context) {
    // Mock viewer avatars based on viewerCount hash
    final base = live.viewerCount % 70;
    final avatarUrls = [
      'https://i.pravatar.cc/150?img=${base + 1}',
      'https://i.pravatar.cc/150?img=${base + 2}',
      'https://i.pravatar.cc/150?img=${base + 3}',
      'https://i.pravatar.cc/150?img=${base + 4}',
    ];
    final shownAvatars = avatarUrls.take(3).toList();
    final extraCount = (live.viewerCount - 3).clamp(0, 999);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Get.toNamed(AppRoutes.partyRoom, arguments: live);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Thumbnail ──────────────────────────────────────────
                  _CardThumbnail(
                    url: live.thumbnail,
                    hostName: live.hostName,
                    showFirstRecharge: _showFirstRecharge,
                  ),
                  const SizedBox(width: 12),

                  // ── Info column ────────────────────────────────────────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Host name + flag
                        Text(
                          '${live.hostName} ${live.country.isNotEmpty ? _partyFlag(live.country) : ''}',
                          style: const TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Poppins',
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),

                        // Category badge
                        _CategoryBadge(
                          emoji: _catMeta['emoji'] as String,
                          label: _category,
                          color: _catMeta['color'] as Color,
                        ),
                        const SizedBox(height: 8),

                        // Viewer avatars + count + bar chart
                        Row(
                          children: [
                            // Stacked avatars
                            _StackedAvatars(
                              urls: shownAvatars,
                              extraCount: extraCount,
                            ),
                            const Spacer(),
                            // Bar chart + viewer count
                            Row(
                              children: [
                                const Icon(
                                  Icons.bar_chart_rounded,
                                  color: Color(0xFFAAAAAA),
                                  size: 15,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  _partyFmt(live.viewerCount),
                                  style: const TextStyle(
                                    color: Color(0xFFAAAAAA),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // PARTY button (bottom-right of info column)
                        Align(
                          alignment: Alignment.centerRight,
                          child: _PartyButton(
                            onTap: () {
                              HapticFeedback.mediumImpact();
                              Get.toNamed(AppRoutes.partyRoom, arguments: live);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Region badge (top-right overlay) ──────────────────────────
            if (_showRegionBadge)
              Positioned(
                top: 10,
                right: 10,
                child: _RegionBadge(
                  number: _regionNo,
                  color: _regionColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Card Thumbnail ───────────────────────────────────────────────────────────
class _CardThumbnail extends StatelessWidget {
  final String url;
  final String hostName;
  final bool showFirstRecharge;

  const _CardThumbnail({
    required this.url,
    required this.hostName,
    required this.showFirstRecharge,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: url.isNotEmpty
              ? Image.network(
                  url,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      width: 72,
                      height: 72,
                      color: const Color(0xFFEEEEEE),
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (_, __, ___) => _Placeholder(name: hostName),
                )
              : _Placeholder(name: hostName),
        ),
        // "First Recharge" badge — bottom of thumbnail
        if (showFirstRecharge)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 18,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF8C42), Color(0xFFFFD700)],
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              alignment: Alignment.center,
              child: const Text(
                'First Recharge',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ─── Placeholder thumbnail ────────────────────────────────────────────────────
class _Placeholder extends StatelessWidget {
  final String name;
  const _Placeholder({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

// ─── Category Badge ───────────────────────────────────────────────────────────
class _CategoryBadge extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;

  const _CategoryBadge({
    required this.emoji,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stacked Avatars ─────────────────────────────────────────────────────────
class _StackedAvatars extends StatelessWidget {
  final List<String> urls;
  final int extraCount;

  const _StackedAvatars({required this.urls, required this.extraCount});

  @override
  Widget build(BuildContext context) {
    const size = 24.0;
    const overlap = 16.0;
    final totalWidth = urls.length * overlap + (size - overlap);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: totalWidth,
          height: size,
          child: Stack(
            children: urls.asMap().entries.map((e) {
              return Positioned(
                left: e.key * overlap,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: ClipOval(
                    child: Image.network(
                      e.value,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFEEEEEE),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        if (extraCount > 0) ...[
          const SizedBox(width: 4),
          Text(
            '$extraCount',
            style: const TextStyle(
              color: Color(0xFF888888),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Region Badge ─────────────────────────────────────────────────────────────
class _RegionBadge extends StatelessWidget {
  final int number;
  final Color color;

  const _RegionBadge({required this.number, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('👑', style: TextStyle(fontSize: 10)),
          const SizedBox(width: 3),
          Text(
            'Region No.$number',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PARTY Button ─────────────────────────────────────────────────────────────
/// The distinctive orange "🎥 PARTY" pill button from the reference image.
class _PartyButton extends StatelessWidget {
  final VoidCallback onTap;
  const _PartyButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFF8C42), Color(0xFFFFB347)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF8C42).withValues(alpha: 0.40),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_rounded, color: Colors.white, size: 14),
            SizedBox(width: 5),
            Text(
              'PARTY',
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Promo Banner ─────────────────────────────────────────────────────────────
/// Inline promotional banner matching the reference image purple gradient card.
class _PartyPromoBanner extends StatelessWidget {
  const _PartyPromoBanner();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.events),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        height: 88,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9C27B0).withValues(alpha: 0.20),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // Left: dark purple "Event" section
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 90,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF4A148C), Color(0xFF7B1FA2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Event',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '(+8)',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'live event medal!',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 9,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              // Right: light purple content
              Positioned(
                left: 90,
                top: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFCE93D8), Color(0xFFF8BBD9)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'Like ',
                              style: TextStyle(
                                color: Color(0xFF6A1B9A),
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            TextSpan(
                              text: 'Coins in a Moment!',
                              style: TextStyle(
                                color: Color(0xFF1A1A1A),
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Like the post: Get 10 coins.',
                        style: TextStyle(
                          color: Color(0xFF555555),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Engage & Win Official Rewards!',
                        style: TextStyle(
                          color: Color(0xFF6A1B9A),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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
    );
  }
}

// ─── Empty State ──────────────────────────────────────────────────────────────
class _PartyEmptyState extends StatelessWidget {
  final int tabIdx;
  const _PartyEmptyState({required this.tabIdx});

  @override
  Widget build(BuildContext context) {
    final configs = [
      {
        'icon': Icons.people_outline_rounded,
        'title': 'No Party Friends',
        'subtitle': 'None of the people you follow are in a party right now.',
      },
      {
        'icon': Icons.celebration_rounded,
        'title': 'No Party Rooms',
        'subtitle':
            'No party rooms are live right now.\nBe the first to start one!',
      },
      {
        'icon': Icons.mic_none_rounded,
        'title': 'No Audio Rooms',
        'subtitle':
            'No audio party rooms right now.\nCreate one and invite friends!',
      },
    ];
    final cfg = configs[tabIdx.clamp(0, configs.length - 1)];

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.10),
              ),
              child: Icon(
                cfg['icon'] as IconData,
                color: AppColors.primary,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              cfg['title'] as String,
              style: const TextStyle(
                color: Color(0xFF1A1A1A),
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              cfg['subtitle'] as String,
              style: const TextStyle(
                color: Color(0xFF888888),
                fontSize: 13,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.partyRoom),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8C42), Color(0xFFFFB347)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF8C42).withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.videocam_rounded, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Start a Party',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
