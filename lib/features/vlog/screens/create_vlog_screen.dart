import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/content_filter_service.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Data ---------------------------------------------------------------------
const _transitions = [
  {'id': 'none', 'label': 'None', 'emoji': '?'},
  {'id': 'fade', 'label': 'Fade', 'emoji': '???'},
  {'id': 'slide', 'label': 'Slide', 'emoji': '??'},
  {'id': 'zoom', 'label': 'Zoom', 'emoji': '??'},
  {'id': 'spin', 'label': 'Spin', 'emoji': '??'},
  {'id': 'flash', 'label': 'Flash', 'emoji': '?'},
  {'id': 'wipe', 'label': 'Wipe', 'emoji': '??'},
  {'id': 'glitch', 'label': 'Glitch', 'emoji': '??'},
];

const _textStyles = [
  {'id': 'bold', 'label': 'Bold', 'emoji': '??'},
  {'id': 'neon', 'label': 'Neon', 'emoji': '??'},
  {'id': 'shadow', 'label': 'Shadow', 'emoji': '??'},
  {'id': 'outline', 'label': 'Outline', 'emoji': '?'},
  {'id': 'gradient', 'label': 'Gradient', 'emoji': '??'},
  {'id': 'bubble', 'label': 'Bubble', 'emoji': '??'},
];

const _videoFilters = [
  {'id': 'none', 'label': 'Original', 'emoji': '?', 'color': 0xFF888888},
  {'id': 'warm', 'label': 'Warm', 'emoji': '??', 'color': 0xFFFF8C42},
  {'id': 'cool', 'label': 'Cool', 'emoji': '??', 'color': 0xFF2575FC},
  {'id': 'vivid', 'label': 'Vivid', 'emoji': '??', 'color': 0xFFFF4D8D},
  {'id': 'vintage', 'label': 'Vintage', 'emoji': '??', 'color': 0xFFCD7F32},
  {'id': 'noir', 'label': 'Noir', 'emoji': '???', 'color': 0xFF444444},
  {'id': 'dreamy', 'label': 'Dreamy', 'emoji': '?', 'color': 0xFF9C27B0},
  {'id': 'golden', 'label': 'Golden', 'emoji': '?', 'color': 0xFFFFD700},
];

const _musicTracks = [
  {
    'title': 'Blinding Lights',
    'artist': 'The Weeknd',
    'emoji': '??',
    'duration': '3:20',
  },
  {
    'title': 'Levitating',
    'artist': 'Dua Lipa',
    'emoji': '?',
    'duration': '3:23',
  },
  {'title': 'Stay', 'artist': 'Kid LAROI', 'emoji': '??', 'duration': '2:21'},
  {
    'title': 'Peaches',
    'artist': 'Justin Bieber',
    'emoji': '??',
    'duration': '3:18',
  },
  {
    'title': 'Good 4 U',
    'artist': 'Olivia Rodrigo',
    'emoji': '??',
    'duration': '2:58',
  },
  {'title': 'Butter', 'artist': 'BTS', 'emoji': '??', 'duration': '2:44'},
  {
    'title': 'Kiss Me More',
    'artist': 'Doja Cat',
    'emoji': '??',
    'duration': '3:35',
  },
  {
    'title': 'Montero',
    'artist': 'Lil Nas X',
    'emoji': '??',
    'duration': '2:17',
  },
];

const _categories = [
  {'id': 'daily', 'label': 'Daily Life', 'icon': '??'},
  {'id': 'travel', 'label': 'Travel', 'icon': '??'},
  {'id': 'food', 'label': 'Food', 'icon': '??'},
  {'id': 'gaming', 'label': 'Gaming', 'icon': '??'},
  {'id': 'music', 'label': 'Music', 'icon': '??'},
  {'id': 'fitness', 'label': 'Fitness', 'icon': '??'},
  {'id': 'fashion', 'label': 'Fashion', 'icon': '??'},
  {'id': 'tech', 'label': 'Tech', 'icon': '??'},
];

// --- Screen -------------------------------------------------------------------
class CreateVlogScreen extends StatefulWidget {
  const CreateVlogScreen({super.key});
  @override
  State<CreateVlogScreen> createState() => _CreateVlogScreenState();
}

class _CreateVlogScreenState extends State<CreateVlogScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _captionCtrl = TextEditingController();

  // Setup
  String _category = 'daily';
  bool _isPublic = true;
  bool _isUploading = false;

  // Editor state
  String _transition = 'none';
  String _videoFilter = 'none';
  String _textStyle = 'bold';
  String? _selectedMusic;
  double _musicVolume = 0.7;
  double _videoVolume = 1.0;
  double _trimStart = 0.0;
  double _trimEnd = 1.0;
  double _brightness = 0.5;
  double _contrast = 0.5;
  double _saturation = 0.5;
  double _speed = 1.0;
  final List<Map<String, dynamic>> _textOverlays = [];
  final List<String> _activeStickers = ['??', '?'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _captionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create VLOG',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Get.back(),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _isUploading ? null : _publish,
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                    decoration: BoxDecoration(
                      gradient: _isUploading ? null : AppColors.primaryGradient,
                      color: _isUploading ? AppColors.border : null,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: _isUploading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Text(
                            'Publish',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // -- Video preview ---------------------------------------------
          _VideoPreview(
            filter: _videoFilter,
            stickers: _activeStickers,
            textOverlays: _textOverlays,
            transition: _transition,
          ),
          // -- Trim timeline ---------------------------------------------
          _TrimTimeline(
            start: _trimStart,
            end: _trimEnd,
            onStartChanged: (v) => setState(() => _trimStart = v),
            onEndChanged: (v) => setState(() => _trimEnd = v),
          ),
          // -- Editor tabs -----------------------------------------------
          Container(
            color: AppColors.surface,
            child: TabBar(
              controller: _tabCtrl,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.grey,
              isScrollable: true,
              labelStyle:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: '?? Details'),
                Tab(text: '?? Filters'),
                Tab(text: '?? Edit'),
                Tab(text: '?? Music'),
                Tab(text: '?? Stickers'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _DetailsTab(
                  titleCtrl: _titleCtrl,
                  descCtrl: _descCtrl,
                  category: _category,
                  isPublic: _isPublic,
                  onCategoryChanged: (c) => setState(() => _category = c),
                  onPublicChanged: (v) => setState(() => _isPublic = v),
                ),
                _FiltersTab(
                  videoFilter: _videoFilter,
                  brightness: _brightness,
                  contrast: _contrast,
                  saturation: _saturation,
                  onFilterSelect: (f) => setState(() => _videoFilter = f),
                  onBrightness: (v) => setState(() => _brightness = v),
                  onContrast: (v) => setState(() => _contrast = v),
                  onSaturation: (v) => setState(() => _saturation = v),
                ),
                _EditTab(
                  transition: _transition,
                  textStyle: _textStyle,
                  speed: _speed,
                  videoVolume: _videoVolume,
                  captionCtrl: _captionCtrl,
                  textOverlays: _textOverlays,
                  onTransition: (t) => setState(() => _transition = t),
                  onTextStyle: (s) => setState(() => _textStyle = s),
                  onSpeed: (v) => setState(() => _speed = v),
                  onVideoVolume: (v) => setState(() => _videoVolume = v),
                  onAddText: (text, style) => setState(() {
                    _textOverlays.add({'text': text, 'style': style});
                  }),
                  onRemoveText: (i) =>
                      setState(() => _textOverlays.removeAt(i)),
                ),
                _MusicTab(
                  selectedMusic: _selectedMusic,
                  musicVolume: _musicVolume,
                  onTrackSelect: (t) => setState(() => _selectedMusic = t),
                  onVolumeChange: (v) => setState(() => _musicVolume = v),
                ),
                _StickersTab(
                  activeStickers: _activeStickers,
                  onAdd: (s) => setState(() {
                    if (!_activeStickers.contains(s)) _activeStickers.add(s);
                  }),
                  onRemove: (s) => setState(() => _activeStickers.remove(s)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _publish() async {
    if (_titleCtrl.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please add a title',
          backgroundColor: AppColors.error,);
      return;
    }

    setState(() => _isUploading = true);

    // Content filter check (title + description)
    if (!MockService.enabled) {
      try {
        final filterService = Get.find<ContentFilterService>();
        final titleCheck = await filterService.checkText(_titleCtrl.text);
        final descCheck = _descCtrl.text.isEmpty ||
            await filterService.checkText(_descCtrl.text);

        if (!titleCheck || !descCheck) {
          setState(() => _isUploading = false);
          Get.snackbar(
            'Content Flagged',
            'Your title or description contains inappropriate content',
            backgroundColor: AppColors.error,
            colorText: AppColors.white,
          );
          return;
        }
      } catch (e) {
        Get.log('[CreateVlog] Content filter error: $e');
        // Fail open � allow if filter fails
      }
    }

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isUploading = false);
    Get.back();
    Get.snackbar('Published! ??', 'Your VLOG is now live',
        backgroundColor: AppColors.success, colorText: AppColors.white,);
  }
}

// --- Video Preview ------------------------------------------------------------
class _VideoPreview extends StatelessWidget {
  final String filter, transition;
  final List<String> stickers;
  final List<Map<String, dynamic>> textOverlays;
  const _VideoPreview(
      {required this.filter,
      required this.transition,
      required this.stickers,
      required this.textOverlays,});

  @override
  Widget build(BuildContext context) {
    final filterColor = Color(_videoFilters.firstWhere((f) => f['id'] == filter,
        orElse: () => {'color': 0x00000000},)['color'] as int,);
    return Container(
      height: 200,
      margin: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Stack(fit: StackFit.expand, children: [
        Container(
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,),),
          child: const Center(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                Icon(Icons.video_library_rounded,
                    size: 40, color: AppColors.grey,),
                SizedBox(height: 6),
                Text('Video Preview',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 12,),),
              ],),),
        ),
        if (filter != 'none')
          Positioned.fill(
              child: Container(color: filterColor.withValues(alpha: 0.25)),),
        ...textOverlays.take(3).map((t) => Positioned(
            bottom: 40,
            left: 16,
            child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(6),),
                child: Text(t['text'] as String,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,),),),),),
        if (stickers.isNotEmpty)
          Positioned(
              top: 12,
              right: 12,
              child: Column(
                  children: stickers
                      .take(4)
                      .map((s) => Text(s, style: const TextStyle(fontSize: 24)))
                      .toList(),),),
        if (transition != 'none')
          Positioned(
              top: 12,
              left: 12,
              child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                        _transitions.firstWhere((t) => t['id'] == transition,
                            orElse: () => {'emoji': ''},)['emoji'] as String,
                        style: const TextStyle(fontSize: 12),),
                    const SizedBox(width: 4),
                    Text(transition,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 10),),
                  ],),),),
        Positioned(
            bottom: 12,
            right: 12,
            child: Row(children: [
              _VidBtn(icon: Icons.flip_camera_ios_rounded, onTap: () {
                Get.snackbar('Camera', 'Camera flip is in development.', backgroundColor: AppColors.surface, colorText: Colors.white);
              }),
              const SizedBox(width: 8),
              _VidBtn(icon: Icons.play_arrow_rounded, onTap: () {
                Get.snackbar('Playback', 'Video playback preview is in development.', backgroundColor: AppColors.surface, colorText: Colors.white);
              }),
            ],),),
      ],),
    );
  }
}

// --- Trim Timeline ------------------------------------------------------------
class _TrimTimeline extends StatelessWidget {
  final double start, end;
  final ValueChanged<double> onStartChanged, onEndChanged;
  const _TrimTimeline(
      {required this.start,
      required this.end,
      required this.onStartChanged,
      required this.onEndChanged,});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Trim',
              style: TextStyle(
                  color: AppColors.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,),),
          Text('${(start * 30).round()}s - ${(end * 30).round()}s',
              style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,),),
        ],),
        const SizedBox(height: 4),
        Container(
            height: 32,
            decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(6),),
            child: Row(
                children: List.generate(
                    30,
                    (i) => Expanded(
                        child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 1, vertical: 4,),
                            decoration: BoxDecoration(
                                color: (i / 30 >= start && i / 30 <= end)
                                    ? AppColors.primary.withValues(alpha: 0.4)
                                    : AppColors.border,
                                borderRadius: BorderRadius.circular(2),),),),),),),
        Row(children: [
          Expanded(
              child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Colors.transparent,
                      inactiveTrackColor: Colors.transparent,
                      thumbColor: AppColors.primary,
                      overlayColor: AppColors.primary.withValues(alpha: 0.2),),
                  child: Slider(
                      value: start,
                      max: end - 0.05,
                      onChanged: onStartChanged,),),),
          Expanded(
              child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                      activeTrackColor: Colors.transparent,
                      inactiveTrackColor: Colors.transparent,
                      thumbColor: AppColors.secondary,
                      overlayColor: AppColors.secondary.withValues(alpha: 0.2),),
                  child: Slider(
                      value: end, min: start + 0.05, onChanged: onEndChanged,),),),
        ],),
      ],),
    );
  }
}

// --- Details Tab --------------------------------------------------------------
class _DetailsTab extends StatelessWidget {
  final TextEditingController titleCtrl, descCtrl;
  final String category;
  final bool isPublic;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<bool> onPublicChanged;
  const _DetailsTab(
      {required this.titleCtrl,
      required this.descCtrl,
      required this.category,
      required this.isPublic,
      required this.onCategoryChanged,
      required this.onPublicChanged,});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _VLabel('Title'),
          TextField(
              controller: titleCtrl,
              style: const TextStyle(color: AppColors.white),
              maxLength: 80,
              decoration: _inputDec('Give your VLOG a catchy title...'),),
          const SizedBox(height: 12),
          const _VLabel('Description'),
          TextField(
              controller: descCtrl,
              style: const TextStyle(color: AppColors.white),
              maxLines: 3,
              decoration: _inputDec('Tell viewers what this VLOG is about...'),),
          const SizedBox(height: 16),
          const _VLabel('Category'),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final sel = category == c['id'];
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onCategoryChanged(c['id'] as String),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8,),
                        decoration: BoxDecoration(
                            gradient: sel ? AppColors.primaryGradient : null,
                            color: sel ? null : AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: sel
                                    ? Colors.transparent
                                    : AppColors.border,),),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(c['icon'] as String,
                              style: const TextStyle(fontSize: 14),),
                          const SizedBox(width: 6),
                          Text(c['label'] as String,
                              style: TextStyle(
                                  color: sel
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight:
                                      sel ? FontWeight.w600 : FontWeight.w400,),),
                        ],),),
                  ),
                );
              }).toList(),),
          const SizedBox(height: 16),
          Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),),
              child: Row(children: [
                Icon(
                    isPublic
                        ? Icons.public_rounded
                        : Icons.lock_outline_rounded,
                    color: AppColors.grey,
                    size: 20,),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(isPublic ? 'Public' : 'Private',
                          style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w500,),),
                      Text(isPublic ? 'Anyone can watch' : 'Only you can watch',
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 12,),),
                    ],),),
                Switch(
                    value: isPublic,
                    onChanged: onPublicChanged,
                    activeThumbColor: AppColors.primary,),
              ],),),
        ],),);
  }
}

// --- Filters Tab --------------------------------------------------------------
class _FiltersTab extends StatelessWidget {
  final String videoFilter;
  final double brightness, contrast, saturation;
  final ValueChanged<String> onFilterSelect;
  final ValueChanged<double> onBrightness, onContrast, onSaturation;
  const _FiltersTab(
      {required this.videoFilter,
      required this.brightness,
      required this.contrast,
      required this.saturation,
      required this.onFilterSelect,
      required this.onBrightness,
      required this.onContrast,
      required this.onSaturation,});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _VLabel('Color Filters'),
          SizedBox(
              height: 90,
              child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _videoFilters.length,
                  itemBuilder: (_, i) {
                    final f = _videoFilters[i];
                    final sel = videoFilter == f['id'];
                    final color = Color(f['color'] as int);
                    return GestureDetector(
                        onTap: () => onFilterSelect(f['id'] as String),
                        child: Container(
                            width: 70,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                                color: sel
                                    ? color.withValues(alpha: 0.2)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: sel ? color : AppColors.border,
                                    width: sel ? 2 : 1,),),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(f['emoji'] as String,
                                      style: const TextStyle(fontSize: 24),),
                                  const SizedBox(height: 4),
                                  Text(f['label'] as String,
                                      style: TextStyle(
                                          color: sel ? color : AppColors.grey,
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,),
                                      textAlign: TextAlign.center,),
                                ],),),);
                  },),),
          const SizedBox(height: 20),
          const _VLabel('Adjustments'),
          _AdjSlider(
              label: 'Brightness',
              value: brightness,
              color: AppColors.coinGold,
              onChanged: onBrightness,),
          _AdjSlider(
              label: 'Contrast',
              value: contrast,
              color: AppColors.white,
              onChanged: onContrast,),
          _AdjSlider(
              label: 'Saturation',
              value: saturation,
              color: AppColors.primary,
              onChanged: onSaturation,),
        ],),);
  }
}

// --- Edit Tab -----------------------------------------------------------------
class _EditTab extends StatelessWidget {
  final String transition, textStyle;
  final double speed, videoVolume;
  final TextEditingController captionCtrl;
  final List<Map<String, dynamic>> textOverlays;
  final ValueChanged<String> onTransition, onTextStyle;
  final ValueChanged<double> onSpeed, onVideoVolume;
  final Function(String, String) onAddText;
  final ValueChanged<int> onRemoveText;
  const _EditTab(
      {required this.transition,
      required this.textStyle,
      required this.speed,
      required this.videoVolume,
      required this.captionCtrl,
      required this.textOverlays,
      required this.onTransition,
      required this.onTextStyle,
      required this.onSpeed,
      required this.onVideoVolume,
      required this.onAddText,
      required this.onRemoveText,});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _VLabel('Transitions'),
          SizedBox(
              height: 80,
              child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _transitions.length,
                  itemBuilder: (_, i) {
                    final t = _transitions[i];
                    final sel = transition == t['id'];
                    return GestureDetector(
                        onTap: () => onTransition(t['id'] as String),
                        child: Container(
                            width: 68,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                                color: sel
                                    ? AppColors.primary.withValues(alpha: 0.2)
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: sel
                                        ? AppColors.primary
                                        : AppColors.border,),),
                            child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(t['emoji'] as String,
                                      style: const TextStyle(fontSize: 22),),
                                  const SizedBox(height: 4),
                                  Text(t['label'] as String,
                                      style: TextStyle(
                                          color: sel
                                              ? AppColors.primary
                                              : AppColors.grey,
                                          fontSize: 9,
                                          fontWeight: sel
                                              ? FontWeight.w700
                                              : FontWeight.w400,),
                                      textAlign: TextAlign.center,),
                                ],),),);
                  },),),
          const SizedBox(height: 16),
          const _VLabel('Playback Speed'),
          Row(
              children: [0.5, 0.75, 1.0, 1.5, 2.0].map((s) {
            final sel = speed == s;
            return Expanded(
                child: GestureDetector(
                    onTap: () => onSpeed(s),
                    child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                            gradient: sel ? AppColors.primaryGradient : null,
                            color: sel ? null : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: sel
                                    ? Colors.transparent
                                    : AppColors.border,),),
                        child: Text('${s}x',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: sel ? Colors.white : AppColors.grey,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,),),),),);
          }).toList(),),
          const SizedBox(height: 16),
          const _VLabel('Video Volume'),
          _AdjSlider(
              label: 'Volume',
              value: videoVolume,
              color: AppColors.info,
              onChanged: onVideoVolume,),
          const SizedBox(height: 16),
          const _VLabel('Add Text'),
          Row(
              children: _textStyles.map((s) {
            final sel = textStyle == s['id'];
            return Expanded(
                child: GestureDetector(
                    onTap: () => onTextStyle(s['id'] as String),
                    child: Container(
                        margin: const EdgeInsets.only(right: 4),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                            color: sel
                                ? AppColors.primary.withValues(alpha: 0.2)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: sel
                                    ? AppColors.primary
                                    : AppColors.border,),),
                        child: Column(children: [
                          Text(s['emoji'] as String,
                              style: const TextStyle(fontSize: 14),),
                          Text(s['label'] as String,
                              style: TextStyle(
                                  color:
                                      sel ? AppColors.primary : AppColors.grey,
                                  fontSize: 8,),
                              textAlign: TextAlign.center,),
                        ],),),),);
          }).toList(),),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
                child: TextField(
                    controller: captionCtrl,
                    style:
                        const TextStyle(color: AppColors.white, fontSize: 13),
                    decoration: InputDecoration(
                        hintText: 'Type caption text...',
                        hintStyle: const TextStyle(color: AppColors.hintText),
                        filled: true,
                        fillColor: AppColors.inputFill,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10,),),),),
            const SizedBox(width: 8),
            GestureDetector(
                onTap: () {
                  if (captionCtrl.text.trim().isNotEmpty) {
                    onAddText(captionCtrl.text.trim(), textStyle);
                    captionCtrl.clear();
                  }
                },
                child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,),
                    child: const Icon(Icons.add_rounded,
                        color: Colors.white, size: 20,),),),
          ],),
          if (textOverlays.isNotEmpty) ...[
            const SizedBox(height: 10),
            ...textOverlays.asMap().entries.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),),
                child: Row(children: [
                  const Icon(Icons.text_fields_rounded,
                      color: AppColors.primary, size: 16,),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(e.value['text'] as String,
                          style: const TextStyle(
                              color: AppColors.white, fontSize: 12,),),),
                  GestureDetector(
                      onTap: () => onRemoveText(e.key),
                      child: const Icon(Icons.close_rounded,
                          color: AppColors.grey, size: 16,),),
                ],),),),
          ],
        ],),);
  }
}

// --- Music Tab ----------------------------------------------------------------
class _MusicTab extends StatelessWidget {
  final String? selectedMusic;
  final double musicVolume;
  final ValueChanged<String> onTrackSelect;
  final ValueChanged<double> onVolumeChange;
  const _MusicTab(
      {required this.selectedMusic,
      required this.musicVolume,
      required this.onTrackSelect,
      required this.onVolumeChange,});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _VLabel('Background Music'),
          if (selectedMusic != null && selectedMusic!.isNotEmpty) ...[
            Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),),
                child: Row(children: [
                  const Icon(Icons.music_note_rounded,
                      color: Colors.white, size: 20,),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('Now: $selectedMusic',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,),),),
                  GestureDetector(
                      onTap: () => onTrackSelect(''),
                      child: const Icon(Icons.close_rounded,
                          color: Colors.white70, size: 18,),),
                ],),),
            _AdjSlider(
                label: 'Music Volume',
                value: musicVolume,
                color: AppColors.primary,
                onChanged: onVolumeChange,),
            const SizedBox(height: 12),
          ],
          ..._musicTracks.map((track) {
            final sel = selectedMusic == track['title'];
            return GestureDetector(
                onTap: () => onTrackSelect(track['title'] as String),
                child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12,),
                    decoration: BoxDecoration(
                        color: sel
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: sel ? AppColors.primary : AppColors.border,),),
                    child: Row(children: [
                      Text(track['emoji'] as String,
                          style: const TextStyle(fontSize: 22),),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(track['title'] as String,
                                style: TextStyle(
                                    color: sel
                                        ? AppColors.primary
                                        : AppColors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,),),
                            Text(track['artist'] as String,
                                style: const TextStyle(
                                    color: AppColors.grey, fontSize: 11,),),
                          ],),),
                      Text(track['duration'] as String,
                          style: const TextStyle(
                              color: AppColors.grey, fontSize: 11,),),
                      const SizedBox(width: 8),
                      Icon(
                          sel
                              ? Icons.pause_circle_rounded
                              : Icons.play_circle_outline_rounded,
                          color: sel ? AppColors.primary : AppColors.grey,
                          size: 26,),
                    ],),),);
          }),
        ],),);
  }
}

// --- Stickers Tab -------------------------------------------------------------
class _StickersTab extends StatelessWidget {
  final List<String> activeStickers;
  final ValueChanged<String> onAdd, onRemove;
  const _StickersTab(
      {required this.activeStickers,
      required this.onAdd,
      required this.onRemove,});
  static const _all = [
    '??',
    '??',
    '??',
    '??',
    '?',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
    '??',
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
    '??',
    '??',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (activeStickers.isNotEmpty) ...[
            const _VLabel('Active Stickers (tap to remove)'),
            Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),),
                child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: activeStickers
                        .map((s) => GestureDetector(
                            onTap: () => onRemove(s),
                            child: Stack(children: [
                              Text(s, style: const TextStyle(fontSize: 30)),
                              Positioned(
                                  top: -2,
                                  right: -2,
                                  child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: const BoxDecoration(
                                          color: AppColors.error,
                                          shape: BoxShape.circle,),
                                      child: const Icon(Icons.close_rounded,
                                          color: Colors.white, size: 10,),),),
                            ],),),)
                        .toList(),),),
          ],
          const _VLabel('All Stickers'),
          GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,),
              itemCount: _all.length,
              itemBuilder: (_, i) {
                final s = _all[i];
                final active = activeStickers.contains(s);
                return GestureDetector(
                    onTap: () => active ? onRemove(s) : onAdd(s),
                    child: Container(
                        decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary.withValues(alpha: 0.2)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: active
                                    ? AppColors.primary
                                    : AppColors.border,),),
                        child: Center(
                            child: Text(s,
                                style: const TextStyle(fontSize: 22),),),),);
              },),
        ],),);
  }
}

// --- Shared helpers -----------------------------------------------------------
class _AdjSlider extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;
  const _AdjSlider(
      {required this.label,
      required this.value,
      required this.color,
      required this.onChanged,});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12,),),),
          Expanded(
              child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                      activeTrackColor: color,
                      inactiveTrackColor: AppColors.border,
                      thumbColor: color,
                      trackHeight: 3,),
                  child: Slider(value: value, onChanged: onChanged),),),
          SizedBox(
              width: 36,
              child: Text('${(value * 100).round()}%',
                  style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,),
                  textAlign: TextAlign.right,),),
        ],),);
  }
}

class _VLabel extends StatelessWidget {
  final String text;
  const _VLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text,
          style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,),),);
}

class _VidBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _VidBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
                color: Colors.black54, shape: BoxShape.circle,),
            child: Icon(icon, color: Colors.white, size: 16),),
      ),
    );
}

InputDecoration _inputDec(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.hintText),
      filled: true,
      fillColor: AppColors.inputFill,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none,),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),),
      counterStyle: const TextStyle(color: AppColors.textSecondary),
    );

