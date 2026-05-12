import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/shimmer_loading.dart';
import 'package:sashlive/core/widgets/user_avatar.dart';

class VoiceChatLobbyScreen extends StatefulWidget {
  const VoiceChatLobbyScreen({super.key});

  @override
  State<VoiceChatLobbyScreen> createState() => _VoiceChatLobbyScreenState();
}

class _VoiceChatLobbyScreenState extends State<VoiceChatLobbyScreen> {
  final RxString _selectedTheme = 'All'.obs;
  final RxString _selectedOccupancy = 'All'.obs;
  final RxBool _isLoading = false.obs;

  final List<String> _themeFilters = [
    'All',
    'Music',
    'Chat',
    'Gaming',
    'Social',
    'Party',
  ];

  final List<String> _occupancyFilters = [
    'All',
    'Available',
    'Almost Full',
    'Full',
  ];

  List<LiveModel> get _audioRooms {
    return MockData.lives
        .where((live) =>
            live.type == LiveType.audioRoom && live.status == LiveStatus.live,)
        .toList();
  }

  List<LiveModel> get _filteredRooms {
    var rooms = _audioRooms;

    // Filter by theme
    if (_selectedTheme.value != 'All') {
      rooms = rooms.where((room) {
        final theme = _selectedTheme.value.toLowerCase();
        return room.title.toLowerCase().contains(theme) ||
            room.tags.any((tag) => tag.toLowerCase().contains(theme));
      }).toList();
    }

    // Filter by occupancy
    if (_selectedOccupancy.value != 'All') {
      rooms = rooms.where((room) {
        final occupiedSeats = room.seats.length;
        final maxSeats = room.maxSeats;
        final occupancyRate = occupiedSeats / maxSeats;

        switch (_selectedOccupancy.value) {
          case 'Available':
            return occupancyRate < 0.8; // Less than 80% full
          case 'Almost Full':
            return occupancyRate >= 0.8 && occupancyRate < 1.0;
          case 'Full':
            return occupancyRate >= 1.0;
          default:
            return true;
        }
      }).toList();
    }

    return rooms;
  }

  Future<void> _onRefresh() async {
    _isLoading.value = true;
    await Future.delayed(const Duration(milliseconds: 800));
    _isLoading.value = false;
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: ShaderMask(
          shaderCallback: (bounds) =>
              AppColors.primaryGradient.createShader(bounds),
          child: const Text(
            'Voice Chat Rooms',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins',
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.search),
            icon: const Icon(Icons.search_rounded, color: AppColors.white),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surface,
        onRefresh: _onRefresh,
        child: Column(
          children: [
            // Theme filter chips
            _ThemeFilterRow(
              themes: _themeFilters,
              selectedTheme: _selectedTheme,
            ),

            // Occupancy filter chips
            _OccupancyFilterRow(
              occupancies: _occupancyFilters,
              selectedOccupancy: _selectedOccupancy,
            ),

            // Room count
            Obx(() {
              final count = _filteredRooms.length;
              return Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4,),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.circle,
                              color: AppColors.primary, size: 8,),
                          const SizedBox(width: 4),
                          Text(
                            '$count Active ${count == 1 ? 'Room' : 'Rooms'}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Pull to refresh',
                      style: TextStyle(
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              );
            }),

            // Rooms grid
            Expanded(
              child: Obx(() {
                if (_isLoading.value) {
                  return _buildShimmerGrid();
                }

                final rooms = _filteredRooms;

                if (rooms.isEmpty) {
                  return _buildEmptyState();
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: rooms.length,
                  itemBuilder: (context, index) =>
                      _RoomCard(room: rooms[index]),
                );
              }),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.createVoiceRoom),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          'Create Room',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: 6,
      itemBuilder: (context, index) => const _ShimmerRoomCard(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.mic_off_rounded,
              color: Colors.white,
              size: 50,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Rooms Available',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters or\ncreate your own room!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.createVoiceRoom),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text(
              'Create Room',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Theme Filter Row ---------------------------------------------------------
class _ThemeFilterRow extends StatelessWidget {
  final List<String> themes;
  final RxString selectedTheme;

  const _ThemeFilterRow({
    required this.themes,
    required this.selectedTheme,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: themes.length,
        itemBuilder: (context, i) {
          return Obx(() {
            final isSelected = selectedTheme.value == themes[i];
            return GestureDetector(
              onTap: () => selectedTheme.value = themes[i],
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  gradient: isSelected ? AppColors.primaryGradient : null,
                  color: isSelected ? null : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelected)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(Icons.check_circle_rounded,
                              color: Colors.white, size: 14,),
                        ),
                      Text(
                        themes[i],
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }
}

// --- Occupancy Filter Row -----------------------------------------------------
class _OccupancyFilterRow extends StatelessWidget {
  final List<String> occupancies;
  final RxString selectedOccupancy;

  const _OccupancyFilterRow({
    required this.occupancies,
    required this.selectedOccupancy,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        itemCount: occupancies.length,
        itemBuilder: (context, i) {
          return Obx(() {
            final isSelected = selectedOccupancy.value == occupancies[i];
            return GestureDetector(
              onTap: () => selectedOccupancy.value = occupancies[i],
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.secondary.withValues(alpha: 0.2)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.secondary
                        : AppColors.border.withValues(alpha: 0.5),
                  ),
                ),
                child: Center(
                  child: Text(
                    occupancies[i],
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.secondary
                          : AppColors.textSecondary,
                      fontSize: 11,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }
}

// --- Room Card ----------------------------------------------------------------
class _RoomCard extends StatelessWidget {
  final LiveModel room;

  const _RoomCard({required this.room});

  @override
  Widget build(BuildContext context) {
    final occupiedSeats = room.seats.length;
    final maxSeats = room.maxSeats;
    final occupancyRate = occupiedSeats / maxSeats;

    // Determine theme color based on room title/tags
    Color themeColor = AppColors.primary;
    if (room.title.toLowerCase().contains('music') ||
        room.tags.any((t) => t.toLowerCase().contains('music'))) {
      themeColor = const Color(0xFFFF4D8D);
    } else if (room.title.toLowerCase().contains('gaming') ||
        room.tags.any((t) => t.toLowerCase().contains('gaming'))) {
      themeColor = const Color(0xFF6A11CB);
    } else if (room.title.toLowerCase().contains('chat') ||
        room.tags.any((t) => t.toLowerCase().contains('chat'))) {
      themeColor = const Color(0xFF2575FC);
    } else if (room.title.toLowerCase().contains('social') ||
        room.tags.any((t) => t.toLowerCase().contains('social'))) {
      themeColor = const Color(0xFFFF8C42);
    }

    return GestureDetector(
      onTap: () {
        // Navigate to voice chat room with the room data
        Get.toNamed(AppRoutes.voiceChatRoom, arguments: room);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              themeColor.withValues(alpha: 0.15),
              AppColors.surface,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: themeColor.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: themeColor.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with LIVE badge and viewer count
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.liveRed,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, color: Colors.white, size: 6),
                        SizedBox(width: 4),
                        Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.overlay,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.visibility_rounded,
                            color: AppColors.white, size: 11,),
                        const SizedBox(width: 3),
                        Text(
                          _formatCount(room.viewerCount),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Room theme icon/background
            Expanded(
              child: Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [themeColor, themeColor.withValues(alpha: 0.6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),

            // Room info
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    room.title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Host info
                  Row(
                    children: [
                      UserAvatar(url: room.hostAvatar, size: 20),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          room.hostName,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Seat occupancy
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.border.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: occupancyRate.clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    themeColor,
                                    themeColor.withValues(alpha: 0.7),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '$occupiedSeats/$maxSeats',
                        style: TextStyle(
                          color: themeColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

// --- Shimmer Room Card --------------------------------------------------------
class _ShimmerRoomCard extends StatelessWidget {
  const _ShimmerRoomCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerLoading(
                  width: 50,
                  height: 20,
                  borderRadius: BorderRadius.circular(8),
                ),
                ShimmerLoading(
                  width: 40,
                  height: 18,
                  borderRadius: BorderRadius.circular(8),
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: ShimmerLoading(
                width: 60,
                height: 60,
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoading(
                  width: double.infinity,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 6),
                ShimmerLoading(
                  width: 100,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                ShimmerLoading(
                  width: double.infinity,
                  height: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

