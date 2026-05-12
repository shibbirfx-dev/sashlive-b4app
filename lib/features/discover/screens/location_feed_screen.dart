import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/models/user_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Location Feed Screen -----------------------------------------------------
class LocationFeedScreen extends StatefulWidget {
  const LocationFeedScreen({super.key});
  @override
  State<LocationFeedScreen> createState() => _LocationFeedScreenState();
}

class _LocationFeedScreenState extends State<LocationFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _selectedRadius = '50km';
  String _selectedCity = 'New York';

  static const _radii = ['5km', '10km', '25km', '50km', '100km'];
  static const _cities = [
    'New York', 'Los Angeles', 'London', 'Tokyo', 'São Paulo', 'Seoul', 'Jakarta', 'Manila',
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 180,
            pinned: true,
            backgroundColor: AppColors.background,
            elevation: 0,
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _LocationHeader(
                selectedCity: _selectedCity,
                selectedRadius: _selectedRadius,
                radii: _radii,
                cities: _cities,
                onCityChange: (c) => setState(() => _selectedCity = c),
                onRadiusChange: (r) => setState(() => _selectedRadius = r),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: '📺 Live'),
                Tab(text: '👥 People'),
                Tab(text: '📸 Posts'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _NearbyLiveTab(lives: MockData.lives),
            _NearbyPeopleTab(users: MockData.users),
            _NearbyPostsTab(posts: MockData.posts),
          ],
        ),
      ),
    );
  }
}

class _LocationHeader extends StatelessWidget {
  final String selectedCity, selectedRadius;
  final List<String> radii, cities;
  final Function(String) onCityChange, onRadiusChange;

  const _LocationHeader({required this.selectedCity, required this.selectedRadius, required this.radii, required this.cities, required this.onCityChange, required this.onRadiusChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF0D2137), Color(0xFF1A3A5C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 56, 20, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.location_on_rounded, color: AppColors.info, size: 28),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _showCityPicker(context),
            child: Row(children: [
              Text(selectedCity, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Poppins')),
              const SizedBox(width: 6),
              const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 22),
            ]),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Get.snackbar('📍 Location Updated', 'GPS coordinates fetched successfully', backgroundColor: AppColors.info.withValues(alpha: 0.9), colorText: Colors.white, snackPosition: SnackPosition.TOP);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: AppColors.info.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.info.withValues(alpha: 0.3))),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.my_location_rounded, color: AppColors.info, size: 14),
                SizedBox(width: 6),
                Text('Use GPS', style: TextStyle(color: AppColors.info, fontSize: 11, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        // Radius selector
        Row(children: [
          const Text('Radius: ', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(children: radii.map((r) {
                final sel = selectedRadius == r;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onRadiusChange(r);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.info : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: sel ? Colors.transparent : Colors.white12),
                    ),
                    child: Text(r, style: TextStyle(color: sel ? Colors.white : Colors.white60, fontSize: 12, fontWeight: sel ? FontWeight.w800 : FontWeight.w500)),
                  ),
                );
              }).toList()),
            ),
          ),
        ]),
      ]),
    );
  }

  void _showCityPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: 400,
        decoration: const BoxDecoration(color: Color(0xFF161616), borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(children: [
              const Text('Select City', style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              const Spacer(),
              GestureDetector(onTap: () => Get.back(), child: const Icon(Icons.close_rounded, color: AppColors.grey)),
            ]),
          ),
          const Divider(color: AppColors.border, height: 1),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: cities.length,
              itemBuilder: (_, i) => ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                leading: Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle), child: const Icon(Icons.location_city_rounded, color: AppColors.grey, size: 20)),
                title: Text(cities[i], style: TextStyle(color: selectedCity == cities[i] ? AppColors.info : AppColors.white, fontWeight: selectedCity == cities[i] ? FontWeight.w800 : FontWeight.w500)),
                trailing: selectedCity == cities[i] ? const Icon(Icons.check_circle_rounded, color: AppColors.info, size: 20) : null,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onCityChange(cities[i]);
                  Get.back();
                },
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _NearbyLiveTab extends StatelessWidget {
  final List<LiveModel> lives;
  const _NearbyLiveTab({required this.lives});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 0.75),
      itemCount: lives.length,
      itemBuilder: (_, i) {
        final live = lives[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.watchLive, arguments: live),
          child: Container(
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
            child: Column(children: [
              Expanded(
                child: Stack(children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Image.network(live.thumbnail, width: double.infinity, height: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.surface, child: const Icon(Icons.live_tv_rounded, color: AppColors.grey, size: 32))),
                  ),
                  Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: AppColors.liveRed, borderRadius: BorderRadius.circular(6)), child: const Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)))),
                  Positioned(top: 8, right: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.location_on_rounded, color: AppColors.info, size: 12), const SizedBox(width: 4), Text('${(i + 1) * 2}.${i}km', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))]))),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(live.title, style: const TextStyle(color: AppColors.white, fontSize: 13, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Row(children: [
                    CircleAvatar(radius: 10, backgroundImage: NetworkImage(live.hostAvatar)),
                    const SizedBox(width: 6),
                    Expanded(child: Text(live.hostName, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ]),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _NearbyPeopleTab extends StatelessWidget {
  final List<UserModel> users;
  const _NearbyPeopleTab({required this.users});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: users.length,
      itemBuilder: (_, i) {
        final user = users[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            Stack(children: [
              CircleAvatar(radius: 28, backgroundImage: NetworkImage(user.avatar)),
              if (user.isOnline) Positioned(bottom: 0, right: 0, child: Container(width: 14, height: 14, decoration: BoxDecoration(color: AppColors.online, shape: BoxShape.circle, border: Border.all(color: AppColors.background, width: 2.5)))),
            ]),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user.displayName, style: const TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.info, size: 14),
                  const SizedBox(width: 4),
                  Text('${(i + 1) * 3}.${i * 2}km away • ${user.city}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                ]),
              ]),
            ),
            GestureDetector(
              onTap: () => Get.toNamed(AppRoutes.userProfile, arguments: {'userId': user.uid}),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(24)),
                child: const Text('View', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        );
      },
    );
  }
}

class _NearbyPostsTab extends StatelessWidget {
  final List<PostModel> posts;
  const _NearbyPostsTab({required this.posts});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 4, mainAxisSpacing: 4),
      itemCount: posts.length,
      itemBuilder: (_, i) {
        final post = posts[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post),
          child: Stack(fit: StackFit.expand, children: [
            post.mediaUrls.isNotEmpty
                ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(post.mediaUrls.first, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.surface, child: const Icon(Icons.image_rounded, color: AppColors.grey))))
                : Container(decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(8)), child: const Center(child: Text('📸', style: TextStyle(fontSize: 24)))),
            Positioned(
              bottom: 6, left: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(4)),
                child: Row(children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.info, size: 10),
                  const SizedBox(width: 2),
                  Text('${(i + 1) * 2}km', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ]),
        );
      },
    );
  }
}
