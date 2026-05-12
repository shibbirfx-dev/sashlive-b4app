import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sashlive/core/theme/app_colors.dart';
import 'package:sashlive/core/widgets/gradient_button.dart';
import '../controllers/events_controller.dart';

class CreateEventScreen extends StatefulWidget {
  const CreateEventScreen({super.key});

  @override
  State<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends State<CreateEventScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _prizeController = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 0);
  String _selectedType = 'live';
  bool _isPublic = true;
  int _maxParticipants = 100;
  File? _coverImage;

  final EventsController _controller = Get.find<EventsController>();

  final List<Map<String, dynamic>> _eventTypes = [
    {'id': 'live', 'label': 'Live Concert', 'icon': '🎤'},
    {'id': 'qa', 'label': 'Q&A Session', 'icon': '❓'},
    {'id': 'competition', 'label': 'Competition', 'icon': '🏆'},
    {'id': 'party', 'label': 'Party', 'icon': '🎉'},
    {'id': 'workshop', 'label': 'Workshop', 'icon': '📚'},
    {'id': 'gaming', 'label': 'Gaming', 'icon': '🎮'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('New Event',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover image picker — functional
            GestureDetector(
              onTap: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );
                if (picked != null) {
                  setState(() => _coverImage = File(picked.path));
                }
              },
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient:
                      _coverImage == null ? AppColors.primaryGradient : null,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 8))
                  ],
                  image: _coverImage != null
                      ? DecorationImage(
                          image: FileImage(_coverImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _coverImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_rounded,
                              color: Colors.white, size: 48),
                          SizedBox(height: 12),
                          Text('Upload Cover Image',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16)),
                          Text('Recommended size 1200x600',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                        ],
                      )
                    : Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          margin: const EdgeInsets.all(10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit_rounded,
                                  color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text('Change',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 28),

            const _SectionTitle(title: 'EVENT DETAILS'),
            _buildTextField(
                controller: _titleController,
                label: 'Event Title',
                hint: 'Give your event a catchy name...'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _descController,
                label: 'Description',
                hint: 'What is this event about?',
                maxLines: 3),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _prizeController,
                label: 'Prizes (Optional)',
                hint: 'e.g. 50,000 Coins + Badge'),
            const SizedBox(height: 28),

            const _SectionTitle(title: 'EVENT CATEGORY'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _eventTypes.map((t) {
                final sel = _selectedType == t['id'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedType = t['id'] as String),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGradient : null,
                      color: sel ? null : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: sel ? Colors.transparent : AppColors.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t['icon'] as String,
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text(t['label'] as String,
                            style: TextStyle(
                                color: sel
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            const _SectionTitle(title: 'SCHEDULE'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _buildPicker(
                        icon: Icons.calendar_today_rounded,
                        value:
                            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        onTap: _pickDate)),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildPicker(
                        icon: Icons.access_time_rounded,
                        value: _selectedTime.format(context),
                        onTap: _pickTime)),
              ],
            ),
            const SizedBox(height: 28),

            const _SectionTitle(title: 'PARTICIPANTS & VISIBILITY'),
            const SizedBox(height: 12),
            _buildVisibilityToggle(),
            const SizedBox(height: 16),
            _buildParticipantSelector(),
            const SizedBox(height: 40),

            Obx(() => GradientButton(
                  text: _controller.isLoading.value
                      ? 'CREATING...'
                      : 'PUBLISH EVENT',
                  onPressed: _controller.isLoading.value ? null : _submit,
                  height: 56,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
      {required TextEditingController controller,
      required String label,
      required String hint,
      int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.hintText, fontSize: 14),
            filled: true,
            fillColor: AppColors.inputFill,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1)),
          ),
        ),
      ],
    );
  }

  Widget _buildPicker(
      {required IconData icon,
      required String value,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
            color: AppColors.inputFill,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border)),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary, size: 20),
            const SizedBox(width: 12),
            Text(value,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _buildVisibilityToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border)),
      child: Row(
        children: [
          Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.public_rounded,
                  color: AppColors.primary, size: 22)),
          const SizedBox(width: 16),
          const Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Public Event',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15)),
              Text('Anyone on SashLive can find and join',
                  style:
                      TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ]),
          ),
          Switch(
              value: _isPublic,
              onChanged: (v) => setState(() => _isPublic = v),
              activeThumbColor: AppColors.primary),
        ],
      ),
    );
  }

  Widget _buildParticipantSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Max Participants',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [50, 100, 500, 1000].map((n) {
            final sel = _maxParticipants == n;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _maxParticipants = n),
                child: Container(
                  margin: EdgeInsets.only(right: n == 1000 ? 0 : 8),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: sel ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: sel ? Colors.transparent : AppColors.border),
                  ),
                  child: Center(
                      child: Text('$n',
                          style: TextStyle(
                              color: sel ? Colors.white : AppColors.grey,
                              fontWeight: FontWeight.w800))),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
        context: context,
        initialDate: _selectedDate,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)));
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _pickTime() async {
    final t =
        await showTimePicker(context: context, initialTime: _selectedTime);
    if (t != null) setState(() => _selectedTime = t);
  }

  void _submit() {
    if (_titleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter an event title',
          backgroundColor: AppColors.error, colorText: Colors.white);
      return;
    }

    final startDateTime = DateTime(_selectedDate.year, _selectedDate.month,
        _selectedDate.day, _selectedTime.hour, _selectedTime.minute);

    _controller.createEvent(
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      type: _selectedType,
      startDate: startDateTime,
      endDate: startDateTime.add(const Duration(hours: 2)), // Default 2h
      prize: _prizeController.text.trim().isEmpty
          ? 'Trophy & Fame'
          : _prizeController.text.trim(),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(title,
            style: const TextStyle(
                color: AppColors.primary,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5)),
      );
}
