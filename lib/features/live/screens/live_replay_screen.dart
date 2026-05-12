import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Live Replay / VOD Screen -------------------------------------------------
class LiveReplayScreen extends StatefulWidget {
  const LiveReplayScreen({super.key});
  @override
  State<LiveReplayScreen> createState() => _LiveReplayScreenState();
}

class _LiveReplayScreenState extends State<LiveReplayScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final RxString _selectedFilter = 'All'.obs;

  static const _filters = ['All', 'Music', 'Gaming', 'Dance', 'Chat', 'PK'];

  // Mock replays
  static final _replays = [
    _Replay(
      id: 'r1',
      title: '?? Late Night Chill & Chat',
      hostName: 'Luna Star',
      hostAvatar: 'https://i.pravatar.cc/150?img=5',
      thumbnail: 'https://picsum.photos/seed/replay1/400/600',
      duration: const Duration(hours: 2, minutes: 34),
      views: 45200,
      likes: 8900,
      gifts: 12000,
      category: 'Chat',
      recordedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    _Replay(
      id: 'r2',
      title: '?? Dance Battle LIVE!',
      hostName: 'Sofia',
      hostAvatar: 'https://i.pravatar.cc/150?img=9',
      thumbnail: 'https://picsum.photos/seed/replay2/400/600',
      duration: const Duration(hours: 1, minutes: 45),
      views: 89000,
      likes: 34000,
      gifts: 56000,
      category: 'Dance',
      recordedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    _Replay(
      id: 'r3',
      title: '?? Original Songs & Covers',
      hostName: 'Kai ??',
      hostAvatar: 'https://i.pravatar.cc/150?img=12',
      thumbnail: 'https://picsum.photos/seed/replay3/400/600',
      duration: const Duration(hours: 3, minutes: 12),
      views: 23400,
      likes: 5600,
      gifts: 8900,
      category: 'Music',
      recordedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
    _Replay(
      id: 'r4',
      title: '?? Ranked Grind - Road to Top 1',
      hostName: 'Alex Gamer',
      hostAvatar: 'https://i.pravatar.cc/150?img=8',
      thumbnail: 'https://picsum.photos/seed/replay4/400/600',
      duration: const Duration(hours: 4, minutes: 20),
      views: 67000,
      likes: 18000,
      gifts: 23000,
      category: 'Gaming',
      recordedAt: DateTime.now().subtract(const Duration(days: 4)),
    ),
    _Replay(
      id: 'r5',
      title: '?? Epic PK Battle - 3 Rounds',
      hostName: 'Sofia',
      hostAvatar: 'https://i.pravatar.cc/150?img=9',
      thumbnail: 'https://picsum.photos/seed/replay5/400/600',
      duration: const Duration(minutes: 45),
      views: 120000,
      likes: 45000,
      gifts: 89000,
      category: 'PK',
      recordedAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  List<_Replay> get _filtered {
    if (_selectedFilter.value == 'All') return _replays;
    return _replays.where((r) => r.category == _selectedFilter.value).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          tooltip: 'Back',
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Live Replays',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'All Replays'),
            Tab(text: 'My Replays'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _AllReplaysTab(
            replays: _replays,
            filtered: _filtered,
            selectedFilter: _selectedFilter,
            filters: _filters,
          ),
          _MyReplaysTab(),
        ],
      ),
    );
  }
}

// --- All Replays Tab ----------------------------------------------------------
class _AllReplaysTab extends StatelessWidget {
  final List<_Replay> replays;
  final List<_Replay> filtered;
  final RxString selectedFilter;
  final List<String> filters;
  const _AllReplaysTab({
    required this.replays,
    required this.filtered,
    required this.selectedFilter,
    required this.filters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Filter chips
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: filters.length,
            itemBuilder: (_, i) {
              final f = filters[i];
              return Obx(() {
                final isSelected = selectedFilter.value == f;
                return GestureDetector(
                  onTap: () => selectedFilter.value = f,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.primaryGradient : null,
                      color: isSelected ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color:
                            isSelected ? Colors.transparent : AppColors.border,
                      ),
                    ),
                    child: Text(
                      f,
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              });
            },
          ),
        ),
        // Replay grid
        Expanded(
          child: Obx(() {
            final list = filtered;
            return GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 100),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.65,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) => _ReplayCard(replay: list[i]),
            );
          }),
        ),
      ],
    );
  }
}

// --- My Replays Tab -----------------------------------------------------------
class _MyReplaysTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final myReplays = _LiveReplayScreenState._replays
        .where((r) => r.hostName == 'Demo User')
        .toList();

    if (myReplays.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.video_library_rounded,
              color: AppColors.grey,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text(
              'No replays yet',
              style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your live stream recordings will appear here',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Get.back(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Go Live Now',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: myReplays.length,
      itemBuilder: (_, i) => _ReplayListItem(replay: myReplays[i]),
    );
  }
}

// --- Replay Card --------------------------------------------------------------
class _ReplayCard extends StatelessWidget {
  final _Replay replay;
  const _ReplayCard({required this.replay});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showPlayer(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(14)),
                    child: Image.network(
                      replay.thumbnail,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(
                          Icons.play_circle_outline_rounded,
                          color: AppColors.grey,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                  // Play overlay
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_filled_rounded,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                  // Duration badge
                  Positioned(
                    bottom: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _fmtDuration(replay.duration),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  // Category badge
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        replay.category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    replay.title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 8,
                        backgroundImage: NetworkImage(replay.hostAvatar),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          replay.hostName,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.visibility_rounded,
                        color: AppColors.grey,
                        size: 11,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _fmt(replay.views),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.grey,
                        size: 11,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _fmt(replay.likes),
                        style: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 10,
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

  void _showPlayer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ReplayPlayerSheet(replay: replay),
    );
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) return '${h}h ${m}m';
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Replay List Item ---------------------------------------------------------
class _ReplayListItem extends StatelessWidget {
  final _Replay replay;
  const _ReplayListItem({required this.replay});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 80,
              height: 80,
              child: Stack(
                children: [
                  Image.network(
                    replay.thumbnail,
                    fit: BoxFit.cover,
                    width: 80,
                    height: 80,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.surface,
                      child: const Icon(
                        Icons.play_circle_outline_rounded,
                        color: AppColors.grey,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.3),
                      child: const Center(
                        child: Icon(
                          Icons.play_circle_filled_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  replay.title,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.visibility_rounded,
                      color: AppColors.grey,
                      size: 12,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${_fmt(replay.views)} views',
                      style:
                          const TextStyle(color: AppColors.grey, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.snackbar(
                          'Share Replay',
                          'Sharing ${replay.title}...',
                          backgroundColor: AppColors.info,
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text(
                          'Share',
                          style:
                              TextStyle(color: AppColors.white, fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        Get.dialog(
                          AlertDialog(
                            backgroundColor: AppColors.surface,
                            title: const Text('Delete Replay',
                                style: TextStyle(color: AppColors.white)),
                            content: const Text(
                                'Are you sure you want to delete this replay?',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                            actions: [
                              TextButton(
                                onPressed: () => Get.back(),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.back();
                                  Get.snackbar('Deleted', 'Replay removed',
                                      backgroundColor: AppColors.error,
                                      colorText: Colors.white);
                                },
                                child: const Text('Delete',
                                    style: TextStyle(color: AppColors.error)),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Text(
                          'Delete',
                          style:
                              TextStyle(color: AppColors.error, fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Replay Player Sheet ------------------------------------------------------
class _ReplayPlayerSheet extends StatefulWidget {
  final _Replay replay;
  const _ReplayPlayerSheet({required this.replay});
  @override
  State<_ReplayPlayerSheet> createState() => _ReplayPlayerSheetState();
}

class _ReplayPlayerSheetState extends State<_ReplayPlayerSheet> {
  bool _isPlaying = false;
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Video area
          Expanded(
            child: Stack(
              children: [
                // Thumbnail as placeholder
                Image.network(
                  widget.replay.thumbnail,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surface,
                    child: const Center(
                      child: Icon(
                        Icons.play_circle_outline_rounded,
                        color: AppColors.grey,
                        size: 80,
                      ),
                    ),
                  ),
                ),
                // Play/pause overlay
                Positioned.fill(
                  child: GestureDetector(
                    onTap: () => setState(() => _isPlaying = !_isPlaying),
                    child: Container(
                      color: Colors.transparent,
                      child: Center(
                        child: AnimatedOpacity(
                          opacity: _isPlaying ? 0.0 : 1.0,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // Top bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.replay.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(
                          Icons.fullscreen_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Controls
          Container(
            color: const Color(0xFF111111),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Progress bar
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.border,
                    thumbColor: AppColors.primary,
                    thumbShape:
                        const RoundSliderThumbShape(enabledThumbRadius: 6),
                    trackHeight: 3,
                  ),
                  child: Slider(
                    value: _progress,
                    onChanged: (v) => setState(() => _progress = v),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _fmtProgress(_progress, widget.replay.duration),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      _fmtDuration(widget.replay.duration),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      tooltip: 'Replay 10 seconds',
                      icon: const Icon(
                        Icons.replay_10_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () {
                        setState(() {
                          _progress = (_progress - 0.05).clamp(0.0, 1.0);
                        });
                      },
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _isPlaying = !_isPlaying),
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Forward 10 seconds',
                      icon: const Icon(
                        Icons.forward_10_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () {
                        setState(() {
                          _progress = (_progress + 0.05).clamp(0.0, 1.0);
                        });
                      },
                    ),
                    IconButton(
                      tooltip: 'Share',
                      icon: const Icon(
                        Icons.share_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () {
                        Get.snackbar(
                          'Share Replay',
                          'Sharing ${widget.replay.title}...',
                          backgroundColor: AppColors.info,
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Like',
                      icon: const Icon(
                        Icons.favorite_border_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      onPressed: () {
                        Get.snackbar(
                          'Liked!',
                          'You liked this replay',
                          backgroundColor: AppColors.primary,
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 1),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtProgress(double p, Duration total) {
    final secs = (total.inSeconds * p).toInt();
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    if (h > 0) {
      return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

class _Replay {
  final String id;
  final String title;
  final String hostName;
  final String hostAvatar;
  final String thumbnail;
  final Duration duration;
  final int views;
  final int likes;
  final int gifts;
  final String category;
  final DateTime recordedAt;
  const _Replay({
    required this.id,
    required this.title,
    required this.hostName,
    required this.hostAvatar,
    required this.thumbnail,
    required this.duration,
    required this.views,
    required this.likes,
    required this.gifts,
    required this.category,
    required this.recordedAt,
  });
}
