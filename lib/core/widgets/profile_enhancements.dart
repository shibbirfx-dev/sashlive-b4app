import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';
import 'animated_badge.dart';

/// Profile Visitor Tracker
class ProfileVisitorTracker extends StatelessWidget {
  final int visitorCount;
  final List<String> recentVisitorAvatars;
  final VoidCallback onTap;

  const ProfileVisitorTracker({
    super.key,
    required this.visitorCount,
    required this.recentVisitorAvatars,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.3),
              AppColors.primary.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.visibility,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              '$visitorCount visitors',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 12),
            // Recent visitor avatars
            SizedBox(
              height: 24,
              child: Stack(
                children: List.generate(
                  recentVisitorAvatars.length.clamp(0, 3),
                  (index) => Positioned(
                    left: index * 16.0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        image: DecorationImage(
                          image: NetworkImage(recentVisitorAvatars[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              color: Colors.white70,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// Avatar Frame Selector
class AvatarFrameSelector extends StatelessWidget {
  final String? currentFrame;
  final Function(String frameId) onFrameSelected;

  const AvatarFrameSelector({
    super.key,
    this.currentFrame,
    required this.onFrameSelected,
  });

  @override
  Widget build(BuildContext context) {
    final frames = [
      {'id': 'none', 'name': 'None', 'color': Colors.grey, 'price': 0},
      {
        'id': 'bronze',
        'name': 'Bronze',
        'color': const Color(0xFFCD7F32),
        'price': 100,
      },
      {
        'id': 'silver',
        'name': 'Silver',
        'color': const Color(0xFFC0C0C0),
        'price': 500,
      },
      {
        'id': 'gold',
        'name': 'Gold',
        'color': const Color(0xFFFFD700),
        'price': 1000,
      },
      {
        'id': 'diamond',
        'name': 'Diamond',
        'color': const Color(0xFFB9F2FF),
        'price': 5000,
      },
      {
        'id': 'rainbow',
        'name': 'Rainbow',
        'color': Colors.purple,
        'price': 10000,
      },
    ];

    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Color(0xFF1A1A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white30,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Avatar Frames',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),

          // Frames Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: frames.length,
              itemBuilder: (context, index) {
                final frame = frames[index];
                final isSelected = currentFrame == frame['id'];

                return GestureDetector(
                  onTap: () {
                    onFrameSelected(frame['id'] as String);
                    Get.back();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          (frame['color'] as Color).withValues(alpha: 0.3),
                          (frame['color'] as Color).withValues(alpha: 0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : Colors.white.withValues(alpha: 0.2),
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Frame preview
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: frame['color'] as Color,
                              width: 4,
                            ),
                          ),
                          child: const CircleAvatar(
                            backgroundImage: AssetImage(
                              'assets/images/placeholder_avatar.png',
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          frame['name'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (frame['price'] as int > 0)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.monetization_on,
                                color: Colors.yellow,
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${frame['price']}',
                                style: const TextStyle(
                                  color: Colors.yellow,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        else
                          const Text(
                            'Free',
                            style: TextStyle(
                              color: Colors.green,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        if (isSelected)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 16,
                            ),
                          ),
                      ],
                    ),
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

/// Profile Stats Card
class ProfileStatsCard extends StatelessWidget {
  final int followers;
  final int following;
  final int likes;
  final int posts;

  const ProfileStatsCard({
    super.key,
    required this.followers,
    required this.following,
    required this.likes,
    required this.posts,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.purple.withValues(alpha: 0.3),
            Colors.purple.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.purple.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Followers', followers, Icons.people),
          _buildDivider(),
          _buildStatItem('Following', following, Icons.person_add),
          _buildDivider(),
          _buildStatItem('Likes', likes, Icons.favorite),
          _buildDivider(),
          _buildStatItem('Posts', posts, Icons.grid_on),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          _formatNumber(value),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.2),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

/// Profile Action Buttons
class ProfileActionButtons extends StatelessWidget {
  final bool isFollowing;
  final VoidCallback onFollow;
  final VoidCallback onMessage;
  final VoidCallback onGift;

  const ProfileActionButtons({
    super.key,
    required this.isFollowing,
    required this.onFollow,
    required this.onMessage,
    required this.onGift,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: onFollow,
            style: ElevatedButton.styleFrom(
              backgroundColor: isFollowing ? Colors.grey : AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFollowing ? Icons.check : Icons.person_add,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  isFollowing ? 'Following' : 'Follow',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: onMessage,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Icon(Icons.message, size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: onGift,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Icon(Icons.card_giftcard, size: 20),
          ),
        ),
      ],
    );
  }
}

/// Profile Header with Frame
class ProfileHeaderWithFrame extends StatelessWidget {
  final String avatarUrl;
  final String? frameId;
  final int level;
  final int? vipLevel;
  final String? nobilityTitle;
  final int? nobilityTier;
  final bool isOnline;
  final bool isHost;

  const ProfileHeaderWithFrame({
    super.key,
    required this.avatarUrl,
    this.frameId,
    required this.level,
    this.vipLevel,
    this.nobilityTitle,
    this.nobilityTier,
    this.isOnline = false,
    this.isHost = false,
  });

  Color _getFrameColor() {
    switch (frameId) {
      case 'bronze':
        return const Color(0xFFCD7F32);
      case 'silver':
        return const Color(0xFFC0C0C0);
      case 'gold':
        return const Color(0xFFFFD700);
      case 'diamond':
        return const Color(0xFFB9F2FF);
      case 'rainbow':
        return Colors.purple;
      default:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Avatar with frame
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: frameId != null && frameId != 'none'
                    ? Border.all(
                        color: _getFrameColor(),
                        width: 4,
                      )
                    : null,
                boxShadow: frameId != null && frameId != 'none'
                    ? [
                        BoxShadow(
                          color: _getFrameColor().withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ]
                    : null,
              ),
              child: CircleAvatar(
                radius: 56,
                backgroundImage: NetworkImage(avatarUrl),
              ),
            ),

            // Online indicator
            if (isOnline)
              const Positioned(
                bottom: 5,
                right: 5,
                child: OnlineBadge(),
              ),

            // Level badge
            Positioned(
              bottom: 0,
              child: LevelBadge(level: level),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Badges row
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            if (isHost) const HostBadge(),
            if (vipLevel != null) VIPBadge(level: vipLevel!),
            if (nobilityTitle != null && nobilityTier != null)
              NobilityBadge(title: nobilityTitle!, tier: nobilityTier!),
          ],
        ),
      ],
    );
  }
}

/// Helper function to show avatar frame selector
void showAvatarFrameSelector({
  String? currentFrame,
  required Function(String frameId) onFrameSelected,
}) {
  Get.bottomSheet(
    AvatarFrameSelector(
      currentFrame: currentFrame,
      onFrameSelected: onFrameSelected,
    ),
    isScrollControlled: true,
  );
}
