import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/routes/app_routes.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/voice_chat_controller.dart';

class CreateVoiceRoomScreen extends StatefulWidget {
  const CreateVoiceRoomScreen({super.key});

  @override
  State<CreateVoiceRoomScreen> createState() => _CreateVoiceRoomScreenState();
}

class _CreateVoiceRoomScreenState extends State<CreateVoiceRoomScreen> {
  final _voiceChatController = Get.find<VoiceChatController>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedTheme = 'music';

  // Seat lock configuration: true = locked, false = unlocked
  // Index 0 is always the host seat (unlocked)
  final List<bool> _seatLocks = List.generate(9, (index) => false);

  final List<Map<String, dynamic>> _themes = [
    {'id': 'music', 'label': 'Music', 'icon': '🎵', 'color': 0xFFFF4D8D},
    {'id': 'chat', 'label': 'Chat', 'icon': '💬', 'color': 0xFF2575FC},
    {'id': 'gaming', 'label': 'Gaming', 'icon': '🎮', 'color': 0xFF6A11CB},
    {'id': 'study', 'label': 'Study', 'icon': '📚', 'color': 0xFF00C853},
    {'id': 'social', 'label': 'Social', 'icon': '🌐', 'color': 0xFFFF8C42},
    {'id': 'comedy', 'label': 'Comedy', 'icon': '😂', 'color': 0xFFFFD700},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Voice Room'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Preview card
            Container(
              height: 120,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(
                      _themes.firstWhere(
                          (t) => t['id'] == _selectedTheme,)['color'] as int,
                    ),
                    Color(
                      _themes.firstWhere(
                        (t) => t['id'] == _selectedTheme,
                      )['color'] as int,
                    ).withValues(alpha: 0.5),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _themes.firstWhere(
                          (t) => t['id'] == _selectedTheme,)['icon'] as String,
                      style: const TextStyle(fontSize: 36),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _titleController.text.isEmpty
                          ? 'My Voice Room'
                          : _titleController.text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Text(
                      '9 seats',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const _Label('Room Title *'),
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.white),
              maxLength: 50,
              onChanged: (_) => setState(() {}),
              decoration: _inputDec('Enter room title...'),
            ),
            const SizedBox(height: 8),

            const _Label('Description (Optional)'),
            TextField(
              controller: _descriptionController,
              style: const TextStyle(color: AppColors.white),
              maxLength: 200,
              maxLines: 3,
              decoration: _inputDec('Describe your room...'),
            ),
            const SizedBox(height: 16),

            const _Label('Theme'),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _themes.length,
              itemBuilder: (context, i) {
                final t = _themes[i];
                final sel = _selectedTheme == t['id'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedTheme = t['id'] as String),
                  child: Container(
                    decoration: BoxDecoration(
                      color: sel
                          ? Color(t['color'] as int).withValues(alpha: 0.2)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color:
                            sel ? Color(t['color'] as int) : AppColors.border,
                        width: sel ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(t['icon'] as String,
                            style: const TextStyle(fontSize: 16),),
                        const SizedBox(width: 6),
                        Text(
                          t['label'] as String,
                          style: TextStyle(
                            color: sel
                                ? Color(t['color'] as int)
                                : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            const _Label('Seat Lock Configuration'),
            const Text(
              'Pre-lock seats to control who can join. Seat 1 is reserved for the host.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),

            // Seat lock grid (9 seats)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.2,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final isLocked = _seatLocks[index];
                final isHostSeat = index == 0;

                return GestureDetector(
                  onTap: isHostSeat
                      ? null
                      : () {
                          setState(() {
                            _seatLocks[index] = !_seatLocks[index];
                          });
                        },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isHostSeat
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : isLocked
                              ? AppColors.error.withValues(alpha: 0.2)
                              : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isHostSeat
                            ? AppColors.primary
                            : isLocked
                                ? AppColors.error
                                : AppColors.border,
                        width: isHostSeat || isLocked ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isHostSeat
                              ? Icons.star_rounded
                              : isLocked
                                  ? Icons.lock_rounded
                                  : Icons.mic_rounded,
                          color: isHostSeat
                              ? AppColors.primary
                              : isLocked
                                  ? AppColors.error
                                  : AppColors.grey,
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isHostSeat ? 'Host' : 'Seat ${index + 1}',
                          style: TextStyle(
                            color: isHostSeat
                                ? AppColors.primary
                                : isLocked
                                    ? AppColors.error
                                    : AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!isHostSeat)
                          Text(
                            isLocked ? 'Locked' : 'Open',
                            style: TextStyle(
                              color: isLocked
                                  ? AppColors.error
                                  : AppColors.success,
                              fontSize: 9,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            Obx(
              () => GradientButton(
                text: '??? Create Room',
                isLoading: _voiceChatController.isLoading.value,
                onPressed: _createRoom,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _createRoom() async {
    // Validate title
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a room title',
        backgroundColor: AppColors.error,
        colorText: AppColors.white,
      );
      return;
    }

    // Create room via VoiceChatController
    final room = await _voiceChatController.createRoom(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      themeId: _selectedTheme,
    );

    // If room creation was successful, apply seat locks and navigate
    if (room != null) {
      // Apply seat lock configuration
      for (int i = 1; i < 9; i++) {
        if (_seatLocks[i]) {
          await _voiceChatController.toggleSeatLock(i);
        }
      }

      // Navigate to voice chat room screen
      Get.offNamed(AppRoutes.voiceChatRoom);
    }
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.hintText),
        filled: true,
        fillColor: AppColors.inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        counterStyle: const TextStyle(color: AppColors.textSecondary),
      );
}

class _Label extends StatelessWidget {
  final String text;
  const _Label(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
}
