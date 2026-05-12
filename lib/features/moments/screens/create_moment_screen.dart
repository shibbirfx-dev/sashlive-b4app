import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Create Moment Screen -----------------------------------------------------
class CreateMomentScreen extends StatefulWidget {
  const CreateMomentScreen({super.key});
  @override
  State<CreateMomentScreen> createState() => _CreateMomentScreenState();
}

class _CreateMomentScreenState extends State<CreateMomentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _captionCtrl = TextEditingController();
  String _selectedFilter = 'none';
  String _selectedMusic = '';
  bool _isPublic = true;
  bool _allowComments = true;
  bool _allowReactions = true;
  bool _isPosting = false;
  final List<String> _selectedStickers = [];
  String _selectedDuration = '15s';
  File? _pickedFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMedia() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      setState(() => _pickedFile = File(file.path));
    }
  }

  static const _filters = [
    {'id': 'none', 'label': 'Normal', 'emoji': '✨'},
    {'id': 'warm', 'label': 'Warm', 'emoji': '🌅'},
    {'id': 'cool', 'label': 'Cool', 'emoji': '❄️'},
    {'id': 'vivid', 'label': 'Vivid', 'emoji': '🌈'},
    {'id': 'vintage', 'label': 'Vintage', 'emoji': '📷'},
    {'id': 'noir', 'label': 'Noir', 'emoji': '🖤'},
    {'id': 'dreamy', 'label': 'Dreamy', 'emoji': '🌙'},
    {'id': 'golden', 'label': 'Golden', 'emoji': '✨'},
  ];

  static const _musicTracks = [
    {'title': 'Blinding Lights', 'artist': 'The Weeknd', 'emoji': '🎵'},
    {'title': 'Levitating', 'artist': 'Dua Lipa', 'emoji': '🚀'},
    {'title': 'Stay', 'artist': 'Kid LAROI', 'emoji': '💫'},
    {'title': 'Good 4 U', 'artist': 'Olivia Rodrigo', 'emoji': '🎸'},
    {'title': 'Butter', 'artist': 'BTS', 'emoji': '🧈'},
    {'title': 'Montero', 'artist': 'Lil Nas X', 'emoji': '🎤'},
  ];

  static const _stickers = [
    '😍',
    '🔥',
    '✨',
    '💕',
    '😂',
    '🎉',
    '💯',
    '🌟',
    '😎',
    '🥰',
    '💪',
    '🙌',
    '👑',
    '🌈',
    '🎵',
    '💫',
  ];
  static const _durations = ['5s', '10s', '15s', '30s', '60s'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Create Moment',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          GestureDetector(
            onTap: _isPosting ? null : _post,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                gradient: _isPosting ? null : AppColors.primaryGradient,
                color: _isPosting ? AppColors.border : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: _isPosting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Share',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          GestureDetector(
            onTap: _pickMedia,
            child: _MomentPreview(
              pickedFile: _pickedFile,
              filter: _selectedFilter,
              stickers: _selectedStickers,
              caption: _captionCtrl.text,
            ),
          ),
          // Duration selector
          Container(
            height: 40,
            color: AppColors.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _durations.map((d) {
                final sel = _selectedDuration == d;
                return GestureDetector(
                  onTap: () => setState(() => _selectedDuration = d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      d,
                      style: TextStyle(
                        color: sel ? Colors.white : AppColors.grey,
                        fontSize: 12,
                        fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          // Editor tabs
          Container(
            color: AppColors.surface,
            child: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              labelStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: '🎨 Filters'),
                Tab(text: '🎵 Music'),
                Tab(text: '⚙️ Settings'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _FiltersTab(
                  filters: _filters,
                  selectedFilter: _selectedFilter,
                  stickers: _stickers,
                  activeStickers: _selectedStickers,
                  captionCtrl: _captionCtrl,
                  onFilterSelect: (f) => setState(() => _selectedFilter = f),
                  onStickerToggle: (s) => setState(() {
                    if (_selectedStickers.contains(s)) {
                      _selectedStickers.remove(s);
                    } else {
                      _selectedStickers.add(s);
                    }
                  }),
                  onCaptionChange: (_) => setState(() {}),
                ),
                _MusicTab(
                  tracks: _musicTracks,
                  selectedMusic: _selectedMusic,
                  onSelect: (t) => setState(() => _selectedMusic = t),
                ),
                _SettingsTab(
                  isPublic: _isPublic,
                  allowComments: _allowComments,
                  allowReactions: _allowReactions,
                  onPublicChange: (v) => setState(() => _isPublic = v),
                  onCommentsChange: (v) => setState(() => _allowComments = v),
                  onReactionsChange: (v) => setState(() => _allowReactions = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _post() async {
    setState(() => _isPosting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isPosting = false);
    Get.back();
    Get.snackbar(
      '🎉 Moment Shared!',
      'Your moment is now live for 24 hours',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}

class _MomentPreview extends StatelessWidget {
  final File? pickedFile;
  final String filter;
  final List<String> stickers;
  final String caption;

  const _MomentPreview({
    this.pickedFile,
    required this.filter,
    required this.stickers,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 320,
      width: double.infinity,
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (pickedFile != null)
            Image.file(pickedFile!, fit: BoxFit.cover)
          else
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate_rounded,
                      color: AppColors.primary,
                      size: 48,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Tap to add photo or video',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Best size: 9:16 vertical',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (filter != 'none')
            Positioned.fill(
              child: Container(
                color: _filterColor(filter).withValues(alpha: 0.25),
              ),
            ),
          if (stickers.isNotEmpty)
            Positioned.fill(
              child: Stack(
                children: stickers.asMap().entries.map((entry) {
                  final i = entry.key;
                  final s = entry.value;
                  return Positioned(
                    top: 40.0 + (i * 40),
                    left: 40.0 + (i * 20),
                    child: Text(s, style: const TextStyle(fontSize: 48)),
                  );
                }).toList(),
              ),
            ),
          if (caption.isNotEmpty)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  caption,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          // Camera controls
          Positioned(
            top: 16,
            right: 16,
            child: Row(
              children: [
                _CamBtn(icon: Icons.flip_camera_ios_rounded, onTap: () {}),
                const SizedBox(width: 8),
                _CamBtn(icon: Icons.flash_off_rounded, onTap: () {}),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _filterColor(String f) {
    switch (f) {
      case 'warm':
        return Colors.orange;
      case 'cool':
        return Colors.blue;
      case 'vivid':
        return Colors.pink;
      case 'vintage':
        return Colors.brown;
      case 'noir':
        return Colors.grey;
      case 'dreamy':
        return Colors.purple;
      case 'golden':
        return Colors.amber;
      default:
        return Colors.transparent;
    }
  }
}

class _CamBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CamBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Colors.black45,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      );
}

class _FiltersTab extends StatelessWidget {
  final List<Map<String, String>> filters;
  final String selectedFilter;
  final List<String> stickers;
  final List<String> activeStickers;
  final TextEditingController captionCtrl;
  final Function(String) onFilterSelect;
  final Function(String) onStickerToggle;
  final Function(String) onCaptionChange;

  const _FiltersTab({
    required this.filters,
    required this.selectedFilter,
    required this.stickers,
    required this.activeStickers,
    required this.captionCtrl,
    required this.onFilterSelect,
    required this.onStickerToggle,
    required this.onCaptionChange,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Caption
          TextField(
            controller: captionCtrl,
            style: const TextStyle(color: AppColors.white, fontSize: 14),
            onChanged: onCaptionChange,
            maxLength: 150,
            decoration: InputDecoration(
              hintText: 'Add a caption...',
              hintStyle: const TextStyle(color: AppColors.hintText),
              filled: true,
              fillColor: AppColors.surface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              counterStyle: const TextStyle(color: AppColors.grey),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Filters',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              itemBuilder: (_, i) {
                final f = filters[i];
                final sel = selectedFilter == f['id'];
                return GestureDetector(
                  onTap: () => onFilterSelect(f['id']!),
                  child: Container(
                    width: 64,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: sel ? AppColors.primary : AppColors.border,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(f['emoji']!, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 4),
                        Text(
                          f['label']!,
                          style: TextStyle(
                            color: sel ? AppColors.primary : AppColors.grey,
                            fontSize: 9,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Stickers',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
            ),
            itemCount: stickers.length,
            itemBuilder: (_, i) {
              final s = stickers[i];
              final active = activeStickers.contains(s);
              return GestureDetector(
                onTap: () => onStickerToggle(s),
                child: Container(
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Center(
                    child: Text(s, style: const TextStyle(fontSize: 20)),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MusicTab extends StatelessWidget {
  final List<Map<String, String>> tracks;
  final String selectedMusic;
  final Function(String) onSelect;
  const _MusicTab({
    required this.tracks,
    required this.selectedMusic,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: tracks.length,
      itemBuilder: (_, i) {
        final t = tracks[i];
        final sel = selectedMusic == t['title'];
        return GestureDetector(
          onTap: () => onSelect(sel ? '' : t['title']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: sel
                  ? AppColors.primary.withValues(alpha: 0.1)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: sel
                    ? AppColors.primary.withValues(alpha: 0.4)
                    : AppColors.border,
                width: sel ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Text(t['emoji']!, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t['title']!,
                        style: TextStyle(
                          color: sel ? AppColors.primary : AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        t['artist']!,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  sel
                      ? Icons.pause_circle_rounded
                      : Icons.play_circle_outline_rounded,
                  color: sel ? AppColors.primary : AppColors.grey,
                  size: 26,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsTab extends StatelessWidget {
  final bool isPublic, allowComments, allowReactions;
  final Function(bool) onPublicChange, onCommentsChange, onReactionsChange;
  const _SettingsTab({
    required this.isPublic,
    required this.allowComments,
    required this.allowReactions,
    required this.onPublicChange,
    required this.onCommentsChange,
    required this.onReactionsChange,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        _ToggleItem(
          Icons.public_rounded,
          'Public Moment',
          'Anyone can see this moment',
          isPublic,
          onPublicChange,
        ),
        _ToggleItem(
          Icons.chat_bubble_rounded,
          'Allow Comments',
          'Let viewers comment on your moment',
          allowComments,
          onCommentsChange,
        ),
        _ToggleItem(
          Icons.favorite_rounded,
          'Allow Reactions',
          'Let viewers react to your moment',
          allowReactions,
          onReactionsChange,
        ),
      ],
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final Function(bool) onChanged;
  const _ToggleItem(
    this.icon,
    this.title,
    this.subtitle,
    this.value,
    this.onChanged,
  );

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.grey, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primary,
            ),
          ],
        ),
      );
}
