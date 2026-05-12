import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/shimmer_loading.dart';
import 'package:sashlive/features/live/controllers/live_controller.dart';

// ─── Country filter data ──────────────────────────────────────────────────────
const _kCountries = [
  {'code': 'ALL', 'flag': '', 'name': 'Popular'},
  {'code': 'VN', 'flag': '🇻🇳', 'name': 'Vietnam'},
  {'code': 'PH', 'flag': '🇵🇭', 'name': 'Philippines'},
  {'code': 'ID', 'flag': '🇮🇩', 'name': 'Indonesia'},
  {'code': 'TH', 'flag': '🇹🇭', 'name': 'Thailand'},
  {'code': 'MY', 'flag': '🇲🇾', 'name': 'Malaysia'},
  {'code': 'US', 'flag': '🇺🇸', 'name': 'USA'},
  {'code': 'UK', 'flag': '🇬🇧', 'name': 'UK'},
  {'code': 'IN', 'flag': '🇮🇳', 'name': 'India'},
  {'code': 'KR', 'flag': '🇰🇷', 'name': 'Korea'},
  {'code': 'JP', 'flag': '🇯🇵', 'name': 'Japan'},
  {'code': 'BR', 'flag': '🇧🇷', 'name': 'Brazil'},
  {'code': 'SA', 'flag': '🇸🇦', 'name': 'Saudi'},
  {'code': 'EG', 'flag': '🇪🇬', 'name': 'Egypt'},
  {'code': 'TR', 'flag': '🇹🇷', 'name': 'Turkey'},
];

// ─── Country flag helper ──────────────────────────────────────────────────────
String _flagFor(String code) {
  const map = {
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
    'MX': '🇲🇽',
    'NG': '🇳🇬',
  };
  return map[code] ?? '🌐';
}

// ─── Number formatter ─────────────────────────────────────────────────────────
String _fmtNum(int n) {
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K';
  return n.toString();
}

// ─── Live List Screen (Home) ──────────────────────────────────────────────────
class LiveListScreen extends StatefulWidget {
  const LiveListScreen({super.key});
  @override
  State<LiveListScreen> createState() => _LiveListScreenState();
}

class _LiveListScreenState extends State<LiveListScreen>
    with SingleTickerProviderStateMixin {
  // Top navigation tabs (Poppo Live style)
  final RxInt _topTabIndex = 1.obs; // default: Explore

  // Country / filter chips
  final RxString _selectedCountry = 'ALL'.obs;

  // Grid data
  final LiveController _liveCtrl = Get.find<LiveController>();

  List<LiveModel> get _sortedLives {
    final lives = List<LiveModel>.from(_liveCtrl.liveStreamsList);
    lives.sort((a, b) {
      final sA = a.totalGifts * 2 + a.viewerCount;
      final sB = b.totalGifts * 2 + b.viewerCount;
      return sB.compareTo(sA);
    });
    return lives;
  }

  List<LiveModel> get _filteredLives {
    var lives = _sortedLives;
    if (_selectedCountry.value != 'ALL') {
      lives = lives.where((l) => l.country == _selectedCountry.value).toList();
    }
    switch (_topTabIndex.value) {
      case 0: // Follow
        lives = lives.take(5).toList();
        break;
      case 2: // New
        lives = lives
            .where((l) => DateTime.now().difference(l.startedAt).inMinutes < 30)
            .toList();
        break;
      case 3: // New star
        lives = List<LiveModel>.from(lives)
          ..sort((a, b) => a.viewerCount.compareTo(b.viewerCount));
        lives = lives.take(10).toList();
        break;
    }
    return lives;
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
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        strokeWidth: 2.5,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // ── Sticky header (top tabs + filter chips) ──────────────────
            SliverPersistentHeader(
              pinned: true,
              delegate: _HomeHeaderDelegate(
                topTabIndex: _topTabIndex,
                selectedCountry: _selectedCountry,
              ),
            ),

            // ── Live grid with inline promo banner ───────────────────────
            Obx(() {
              // Loading shimmer
              if (_liveCtrl.isLoadingStreams.value &&
                  _liveCtrl.liveStreamsList.isEmpty) {
                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 100),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (_, __) => const ShimmerLoading(
                        width: double.infinity,
                        height: 220,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      childCount: 6,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                      childAspectRatio: 0.62,
                    ),
                  ),
                );
              }

              final lives = _filteredLives;

              if (lives.isEmpty && !_liveCtrl.isLoadingStreams.value) {
                return SliverToBoxAdapter(
                  child: _EmptyState(tabIndex: _topTabIndex.value),
                );
              }

              // Build a flat list of items: LiveModel or 'promo' sentinel
              // Insert promo banner after every 4 cards (i.e. after index 3, 7, 11…)
              final items = <dynamic>[];
              for (var i = 0; i < lives.length; i++) {
                items.add(lives[i]);
                // After every 4th card insert a full-width promo banner
                if ((i + 1) % 4 == 0 && i + 1 < lives.length) {
                  items.add('promo');
                }
              }

              // Pre-build O(n) index map: items[i] → live-list index
              final liveIndexMap = <int, int>{};
              var liveCounter = 0;
              for (var i = 0; i < items.length; i++) {
                if (items[i] is LiveModel) liveIndexMap[i] = liveCounter++;
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, idx) {
                      final item = items[idx];
                      if (item == 'promo') {
                        return const _PromoBanner();
                      }
                      final live = item as LiveModel;
                      final liveIdx = liveIndexMap[idx]!;
                      // Only render on even live-list indices (left card of each row)
                      if (liveIdx.isOdd) return const SizedBox.shrink();
                      final nextIdx = liveIdx + 1;
                      final hasNext = nextIdx < lives.length;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _LiveCard(live: live)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: hasNext
                                  ? _LiveCard(live: lives[nextIdx])
                                  : const SizedBox(),
                            ),
                          ],
                        ),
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
class _HomeHeaderDelegate extends SliverPersistentHeaderDelegate {
  final RxInt topTabIndex;
  final RxString selectedCountry;

  const _HomeHeaderDelegate({
    required this.topTabIndex,
    required this.selectedCountry,
  });

  // top-tabs row height + filter chips row height + status bar

  @override
  double get minExtent =>
      kToolbarHeight +
      44 +
      MediaQueryData.fromView(
        WidgetsBinding.instance.platformDispatcher.views.first,
      ).padding.top;

  @override
  double get maxExtent => minExtent;

  @override
  bool shouldRebuild(_HomeHeaderDelegate old) => false;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      color: AppColors.background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: top),
          _TopTabsRow(topTabIndex: topTabIndex),
          _FilterChipsRow(selectedCountry: selectedCountry),
        ],
      ),
    );
  }
}

// ─── Top Tabs Row (Follow | Explore | New | New star + icons) ────────────────
class _TopTabsRow extends StatelessWidget {
  final RxInt topTabIndex;
  const _TopTabsRow({required this.topTabIndex});

  static const _tabs = ['Follow', 'Explore', 'New', 'New star'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kToolbarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            // Tab labels
            Expanded(
              child: Obx(
                () => Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: List.generate(_tabs.length, (i) {
                    final active = topTabIndex.value == i;
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        topTabIndex.value = i;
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
                                color:
                                    active ? AppColors.white : AppColors.grey,
                                fontSize: active ? 17 : 14,
                                fontWeight:
                                    active ? FontWeight.w800 : FontWeight.w500,
                                fontFamily: 'Poppins',
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: active ? 20 : 0,
                              height: 3,
                              decoration: BoxDecoration(
                                gradient:
                                    active ? AppColors.primaryGradient : null,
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

            // Search icon
            _IconBtn(
              icon: Icons.search_rounded,
              onTap: () => Get.toNamed(AppRoutes.search),
            ),
            const SizedBox(width: 6),

            // VIP / Shield badge icon
            _VipShieldBtn(),
          ],
        ),
      ),
    );
  }
}

// ─── VIP Shield Button ────────────────────────────────────────────────────────
class _VipShieldBtn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.vip),
      child: Container(
        width: 36,
        height: 36,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFD700).withValues(alpha: 0.35),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.shield_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

// ─── Icon Button ─────────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, color: AppColors.white, size: 22),
      ),
    );
  }
}

// ─── Filter Chips Row ─────────────────────────────────────────────────────────
class _FilterChipsRow extends StatelessWidget {
  final RxString selectedCountry;
  const _FilterChipsRow({required this.selectedCountry});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Obx(
        () => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          itemCount: _kCountries.length + 1, // +1 for filter icon at end
          separatorBuilder: (_, __) => const SizedBox(width: 6),
          itemBuilder: (ctx, i) {
            // Last item: filter icon button
            if (i == _kCountries.length) {
              return GestureDetector(
                onTap: () => _showCountrySheet(ctx, selectedCountry),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.grey,
                    size: 16,
                  ),
                ),
              );
            }

            final c = _kCountries[i];
            final code = c['code'] as String;
            final flag = c['flag'] as String;
            final name = c['name'] as String;
            final isSelected = selectedCountry.value == code;

            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                selectedCountry.value = code;
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isSelected ? null : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppColors.border,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (flag.isNotEmpty) ...[
                      Text(flag, style: const TextStyle(fontSize: 14)),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      name,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.white
                            : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showCountrySheet(BuildContext context, RxString selected) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CountrySheet(selectedCountry: selected),
    );
  }
}

// ─── Country Bottom Sheet ─────────────────────────────────────────────────────
class _CountrySheet extends StatelessWidget {
  final RxString selectedCountry;
  const _CountrySheet({required this.selectedCountry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Filter by Region',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _kCountries.map((c) {
              final code = c['code'] as String;
              final flag = c['flag'] as String;
              final name = c['name'] as String;
              return Obx(() {
                final isSelected = selectedCountry.value == code;
                return GestureDetector(
                  onTap: () {
                    selectedCountry.value = code;
                    Get.back();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isSelected ? Colors.transparent : AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (flag.isNotEmpty) ...[
                          Text(flag, style: const TextStyle(fontSize: 15)),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          name,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.white
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              });
            }).toList(),
          ),
        ],
      ),
    );
  }
}

// ─── Live Card (Poppo Live style) ─────────────────────────────────────────────
class _LiveCard extends StatelessWidget {
  final LiveModel live;
  const _LiveCard({required this.live});

  String get _category {
    if (live.tags.isNotEmpty) return live.tags.first;
    // Derive from type
    switch (live.type) {
      case LiveType.audioRoom:
        return 'Chatting';
      case LiveType.videoRoom:
        return 'Chatting';
      case LiveType.pkBattle:
        return 'Gaming';
      default:
        return 'Chatting';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Get.toNamed(AppRoutes.watchLive, arguments: live);
      },
      child: AspectRatio(
        aspectRatio: 0.62,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.surface,
          ),
          clipBehavior: Clip.hardEdge,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Thumbnail ──────────────────────────────────────────────
              _Thumbnail(url: live.thumbnail, hostName: live.hostName),

              // ── Dark gradient overlay (bottom) ─────────────────────────
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Color(0xDD000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.45, 1.0],
                  ),
                ),
              ),

              // ── Category tag (top-right, Poppo Live style) ─────────────
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _category,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              // ── TOP10 badge (for high-ranking streams) ─────────────────
              if (live.totalGifts > 20000 && !live.pkActive)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🔥', style: TextStyle(fontSize: 9)),
                        SizedBox(width: 2),
                        Text(
                          'TOP10',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── PK badge ──────────────────────────────────────────────
              if (live.pkActive)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      gradient: AppColors.pkGradient,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'PK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),

              // ── LIVE badge (bottom-right, shown when truly live) ───────
              if (live.status == LiveStatus.live)
                Positioned(
                  bottom: 44,
                  right: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: AppColors.liveGradient,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.videocam_rounded,
                            color: Colors.white, size: 10),
                        SizedBox(width: 3),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // ── Bottom info row ────────────────────────────────────────
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title / host name
                      Text(
                        live.title.isNotEmpty ? live.title : live.hostName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      // Flag + bar chart + viewer count
                      Row(
                        children: [
                          if (live.country.isNotEmpty) ...[
                            Text(
                              _flagFor(live.country),
                              style: const TextStyle(fontSize: 12),
                            ),
                            const SizedBox(width: 4),
                          ],
                          const Spacer(),
                          const Icon(
                            Icons.bar_chart_rounded,
                            color: Colors.white70,
                            size: 13,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            _fmtNum(live.viewerCount),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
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

// ─── Thumbnail widget ─────────────────────────────────────────────────────────
class _Thumbnail extends StatelessWidget {
  final String url;
  final String hostName;
  const _Thumbnail({required this.url, required this.hostName});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Text(
            hostName.isNotEmpty ? hostName[0].toUpperCase() : '?',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 36,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppColors.surface,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.surface,
        child:
            const Icon(Icons.live_tv_rounded, color: AppColors.grey, size: 36),
      ),
    );
  }
}

// ─── Promotional Banner (inline between grid rows) ────────────────────────────
class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(AppRoutes.events),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        height: 90,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF7B2FF7), Color(0xFFE040FB)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -30,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Gift icon
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text('🎁', style: TextStyle(fontSize: 26)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  // Text
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Like SashCoins in a Moment!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Like the post: Get 10 coins.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Engage & Win Official Rewards!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Event badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Event',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

// ─── Empty State ──────────────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final int tabIndex;
  const _EmptyState({required this.tabIndex});

  @override
  Widget build(BuildContext context) {
    final configs = [
      {
        'icon': Icons.people_outline_rounded,
        'title': 'No Live Friends',
        'subtitle': 'None of the people you follow are live right now.',
      },
      {
        'icon': Icons.live_tv_rounded,
        'title': 'No Live Streams',
        'subtitle': 'No one is live right now.\nBe the first to go live!',
      },
      {
        'icon': Icons.fiber_new_rounded,
        'title': 'No New Streams',
        'subtitle': 'No new streams in the last 30 minutes.',
      },
      {
        'icon': Icons.star_outline_rounded,
        'title': 'No New Stars',
        'subtitle': 'Check back soon for rising new streamers!',
      },
    ];
    final cfg = configs[tabIndex.clamp(0, configs.length - 1)];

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
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.18),
                    AppColors.secondary.withValues(alpha: 0.10),
                  ],
                ),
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
                color: AppColors.textPrimary,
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
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.goLive),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Text(
                  'Go Live Now',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
