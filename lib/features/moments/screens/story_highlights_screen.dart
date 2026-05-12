import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import '../controllers/story_highlights_controller.dart';

// --- Story Highlights Screen --------------------------------------------------
class StoryHighlightsScreen extends GetView<StoryHighlightsController> {
  const StoryHighlightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is initialized
    if (!Get.isRegistered<StoryHighlightsController>()) {
      Get.put(StoryHighlightsController());
    }

    return _StoryHighlightsBody();
  }
}

class _StoryHighlightsBody extends StatefulWidget {
  @override
  State<_StoryHighlightsBody> createState() => _StoryHighlightsBodyState();
}

class _StoryHighlightsBodyState extends State<_StoryHighlightsBody> {
  bool _isCreating = false;
  final _titleCtrl = TextEditingController();
  String _selectedEmoji = '⭐';
  Color _selectedColor = const Color(0xFFFF4D8D);

  static const _emojiOptions = [
    '⭐',
    '🎥',
    '✈️',
    '🎮',
    '🎵',
    '🌟',
    '💕',
    '🔥',
    '🌈',
    '🎉',
    '💪',
    '🌸',
    '🏆',
    '🎨',
    '🌙',
    '💫',
  ];

  static const _colorOptions = [
    Color(0xFFFF4D8D),
    Color(0xFFFF8C42),
    Color(0xFF6A11CB),
    Color(0xFF2575FC),
    Color(0xFF11998E),
    Color(0xFFFFD700),
    Color(0xFFFF0844),
    Color(0xFF9C27B0),
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<StoryHighlightsController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Story Highlights',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon:
                const Icon(Icons.add_circle_outline, color: AppColors.primary),
            onPressed: () => setState(() => _isCreating = true),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          if (_isCreating)
            _CreateHighlightPanel(
              titleCtrl: _titleCtrl,
              selectedEmoji: _selectedEmoji,
              selectedColor: _selectedColor,
              emojiOptions: _emojiOptions,
              colorOptions: _colorOptions,
              onEmojiSelect: (e) => setState(() => _selectedEmoji = e),
              onColorSelect: (c) => setState(() => _selectedColor = c),
              onCancel: () => setState(() => _isCreating = false),
              onCreate: () {
                if (_titleCtrl.text.trim().isNotEmpty) {
                  controller.addHighlight(
                    _titleCtrl.text.trim(),
                    _selectedEmoji,
                    _selectedColor,
                  );
                  setState(() {
                    _isCreating = false;
                    _titleCtrl.clear();
                  });
                }
              },
            ),
          Expanded(
            child: Obx(() {
              if (controller.highlights.isEmpty) return _EmptyState();
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.0,
                ),
                itemCount: controller.highlights.length,
                itemBuilder: (_, i) => _HighlightCard(
                  highlight: controller.highlights[i],
                  onDelete: () =>
                      controller.deleteHighlight(controller.highlights[i].id),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// --- Create Panel -------------------------------------------------------------
class _CreateHighlightPanel extends StatelessWidget {
  final TextEditingController titleCtrl;
  final String selectedEmoji;
  final Color selectedColor;
  final List<String> emojiOptions;
  final List<Color> colorOptions;
  final Function(String) onEmojiSelect;
  final Function(Color) onColorSelect;
  final VoidCallback onCancel;
  final VoidCallback onCreate;

  const _CreateHighlightPanel({
    required this.titleCtrl,
    required this.selectedEmoji,
    required this.selectedColor,
    required this.emojiOptions,
    required this.colorOptions,
    required this.onEmojiSelect,
    required this.onColorSelect,
    required this.onCancel,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create New Highlight',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: selectedColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child:
                      Text(selectedEmoji, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: titleCtrl,
                  style: const TextStyle(
                      color: AppColors.white, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: 'Summer Trip...',
                    hintStyle: const TextStyle(color: AppColors.grey),
                    filled: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _pickerLabel('Choose Icon'),
          const SizedBox(height: 10),
          _EmojiPicker(
            options: emojiOptions,
            selected: selectedEmoji,
            color: selectedColor,
            onSelect: onEmojiSelect,
          ),
          const SizedBox(height: 20),
          _pickerLabel('Choose Theme Color'),
          const SizedBox(height: 10),
          _ColorPicker(
            options: colorOptions,
            selected: selectedColor,
            onSelect: onColorSelect,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _ActionBtn(
                  label: 'Cancel',
                  onTap: onCancel,
                  isSecondary: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionBtn(
                  label: 'Create',
                  onTap: onCreate,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pickerLabel(String text) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.grey,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      );
}

class _EmojiPicker extends StatelessWidget {
  final List<String> options;
  final String selected;
  final Color color;
  final Function(String) onSelect;

  const _EmojiPicker({
    required this.options,
    required this.selected,
    required this.color,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        itemBuilder: (_, i) {
          final e = options[i];
          final sel = selected == e;
          return GestureDetector(
            onTap: () => onSelect(e),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              width: 50,
              decoration: BoxDecoration(
                color:
                    sel ? color.withValues(alpha: 0.2) : AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: sel ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(e, style: const TextStyle(fontSize: 24)),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ColorPicker extends StatelessWidget {
  final List<Color> options;
  final Color selected;
  final Function(Color) onSelect;

  const _ColorPicker({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: options.map((c) {
        final sel = selected == c;
        return GestureDetector(
          onTap: () => onSelect(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(
                color: sel ? Colors.white : Colors.transparent,
                width: 2.5,
              ),
              boxShadow: sel
                  ? [
                      BoxShadow(
                          color: c.withValues(alpha: 0.4),
                          blurRadius: 8,
                          spreadRadius: 2)
                    ]
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isSecondary;

  const _ActionBtn({
    required this.label,
    required this.onTap,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isSecondary ? AppColors.background : null,
          gradient: isSecondary ? null : AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(16),
          border: isSecondary ? Border.all(color: AppColors.border) : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSecondary ? AppColors.grey : Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

// --- Highlight Card -----------------------------------------------------------
class _HighlightCard extends StatelessWidget {
  final HighlightModel highlight;
  final VoidCallback onDelete;
  const _HighlightCard({required this.highlight, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showViewer(context),
      onLongPress: () => _showOptions(context),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: highlight.coverColor,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: highlight.coverColor.withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  highlight.coverEmoji,
                  style: const TextStyle(fontSize: 36),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              highlight.title,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${highlight.stories} moments',
              style: const TextStyle(color: AppColors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showViewer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _HighlightViewerSheet(highlight: highlight),
    );
  }

  void _showOptions(BuildContext context) {
    HapticFeedback.lightImpact();
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            _optionItem(Icons.edit_rounded, 'Edit Highlight', AppColors.white,
                () => Get.back()),
            _optionItem(Icons.share_rounded, 'Share Highlight', AppColors.white,
                () => Get.back()),
            _optionItem(Icons.delete_rounded, 'Delete', AppColors.error, () {
              Get.back();
              onDelete();
            }),
          ],
        ),
      ),
    );
  }

  Widget _optionItem(
          IconData icon, String label, Color color, VoidCallback onTap) =>
      ListTile(
        leading: Icon(icon, color: color),
        title: Text(label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        onTap: onTap,
      );
}

// --- Highlight Viewer Sheet ---------------------------------------------------
class _HighlightViewerSheet extends StatefulWidget {
  final HighlightModel highlight;
  const _HighlightViewerSheet({required this.highlight});
  @override
  State<_HighlightViewerSheet> createState() => _HighlightViewerSheetState();
}

class _HighlightViewerSheetState extends State<_HighlightViewerSheet> {
  int _currentIndex = 0;
  late final List<String> _images;

  @override
  void initState() {
    super.initState();
    _images = List.generate(
      widget.highlight.stories.clamp(1, 6),
      (i) => 'https://picsum.photos/seed/${widget.highlight.id}$i/400/800',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.95,
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PageView.builder(
            itemCount: _images.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (_, i) => Image.network(
              _images[i],
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => Container(
                color: widget.highlight.coverColor.withValues(alpha: 0.2),
                child: Center(
                  child: Text(
                    widget.highlight.coverEmoji,
                    style: const TextStyle(fontSize: 100),
                  ),
                ),
              ),
            ),
          ),
          // Gradient overlays
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.6),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),
          // Progress bars
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Row(
              children: List.generate(
                _images.length,
                (i) => Expanded(
                  child: Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: i <= _currentIndex
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Top bar
          Positioned(
            top: 40,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: widget.highlight.coverColor,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 10)
                    ],
                  ),
                  child: Center(
                    child: Text(widget.highlight.coverEmoji,
                        style: const TextStyle(fontSize: 24)),
                  ),
                ),
                const SizedBox(width: 14),
                Text(
                  widget.highlight.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 30),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Empty State --------------------------------------------------------------
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
            ),
            child: const Text('📚', style: TextStyle(fontSize: 64)),
          ),
          const SizedBox(height: 24),
          const Text(
            'No Highlights Yet',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Save your best moments and stories permanently in your profile highlights.',
              style:
                  TextStyle(color: AppColors.grey, fontSize: 14, height: 1.5),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
