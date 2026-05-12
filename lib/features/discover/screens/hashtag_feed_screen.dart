import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/mock/mock_data.dart';
import 'package:sashlive/core/models/live_model.dart';
import 'package:sashlive/core/models/post_model.dart';
import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// ─── Hashtag Feed Screen ──────────────────────────────────────────────────────
class HashtagFeedScreen extends StatefulWidget {
  const HashtagFeedScreen({super.key});
  @override
  State<HashtagFeedScreen> createState() => _HashtagFeedScreenState();
}

class _HashtagFeedScreenState extends State<HashtagFeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final String _hashtag = (Get.arguments as Map<String, dynamic>?)?['hashtag'] as String? ?? 'SashLive';
  bool _isFollowing = false;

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
            systemOverlayStyle: SystemUiOverlayStyle.light,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded,
                  color: AppColors.white,),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _HashtagHeader(
                hashtag: _hashtag,
                isFollowing: _isFollowing,
                onFollow: () => setState(() => _isFollowing = !_isFollowing),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              indicatorWeight: 3,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              tabs: const [
                Tab(text: 'Top'),
                Tab(text: 'Recent'),
                Tab(text: 'Live'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            _PostsGrid(posts: MockData.posts),
            _PostsGrid(posts: MockData.posts.reversed.toList()),
            _LiveList(lives: MockData.lives),
          ],
        ),
      ),
    );
  }
}

class _HashtagHeader extends StatelessWidget {
  final String hashtag;
  final bool isFollowing;
  final VoidCallback onFollow;
  const _HashtagHeader(
      {required this.hashtag,
      required this.isFollowing,
      required this.onFollow,});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Color(0xFF1A0533), Color(0xFF0D1B4B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,),
      ),
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 56, 20, 16,),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(16),),
            child: const Center(
                child: Text('#',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,),),),
          ),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('#$hashtag',
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Poppins',),),
                const Text('234.5K posts · Trending',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 12,),),
              ],),),
          GestureDetector(
            onTap: onFollow,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: isFollowing ? null : AppColors.primaryGradient,
                color: isFollowing ? AppColors.surface : null,
                borderRadius: BorderRadius.circular(20),
                border:
                    isFollowing ? Border.all(color: AppColors.border) : null,
              ),
              child: Text(isFollowing ? 'Following' : 'Follow',
                  style: TextStyle(
                      color:
                          isFollowing ? AppColors.textSecondary : Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,),),
            ),
          ),
        ],),
        const SizedBox(height: 12),
        const Row(children: [
          _HashStat('234.5K', 'Posts'),
          SizedBox(width: 20),
          _HashStat('89.2K', 'Followers'),
          SizedBox(width: 20),
          _HashStat('12', 'Live Now'),
        ],),
      ],),
    );
  }
}

class _HashStat extends StatelessWidget {
  final String value, label;
  const _HashStat(this.value, this.label);

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value,
            style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                fontFamily: 'Poppins',),),
        Text(label,
            style:
                const TextStyle(color: AppColors.textSecondary, fontSize: 10),),
      ],);
}

class _PostsGrid extends StatelessWidget {
  final List<PostModel> posts;
  const _PostsGrid({required this.posts});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, crossAxisSpacing: 2, mainAxisSpacing: 2,),
      itemCount: posts.length,
      itemBuilder: (_, i) {
        final post = posts[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.postDetail, arguments: post),
          child: Stack(fit: StackFit.expand, children: [
            post.mediaUrls.isNotEmpty
                ? Image.network(post.mediaUrls.first,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: AppColors.surface,
                        child: const Icon(Icons.image_rounded,
                            color: AppColors.grey,),),)
                : Container(
                    color: AppColors.surface,
                    child: Center(
                        child: Text(
                            post.caption.isNotEmpty
                                ? post.caption.substring(
                                    0, post.caption.length.clamp(0, 30),)
                                : '📝',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 10,),
                            textAlign: TextAlign.center,),),
                  ),
            if (post.type.name == 'reel')
              const Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(Icons.play_circle_filled_rounded,
                      color: Colors.white, size: 18,),),
          ],),
        );
      },
    );
  }
}

class _LiveList extends StatelessWidget {
  final List<LiveModel> lives;
  const _LiveList({required this.lives});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: lives.length,
      itemBuilder: (_, i) {
        final live = lives[i];
        return GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.watchLive, arguments: live),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),),
            child: Row(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(live.thumbnail,
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        width: 72,
                        height: 72,
                        color: AppColors.surface,
                        child: const Icon(Icons.live_tv_rounded,
                            color: AppColors.grey,),),),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(live.title,
                        style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,),
                    const SizedBox(height: 4),
                    Row(children: [
                      CircleAvatar(
                          radius: 10,
                          backgroundImage: NetworkImage(live.hostAvatar),),
                      const SizedBox(width: 4),
                      Text(live.hostName,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 11,),),
                    ],),
                    const SizedBox(height: 4),
                    Row(children: [
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 5, vertical: 2,),
                          decoration: BoxDecoration(
                              color: AppColors.liveRed,
                              borderRadius: BorderRadius.circular(4),),
                          child: const Text('LIVE',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w900,),),),
                      const SizedBox(width: 6),
                      const Icon(Icons.people_rounded,
                          color: AppColors.grey, size: 12,),
                      const SizedBox(width: 3),
                      Text('${live.viewerCount}',
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 11,),),
                    ],),
                  ],),),
            ],),
          ),
        );
      },
    );
  }
}

