import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Feedback Center Screen ---------------------------------------------------
class FeedbackCenterScreen extends StatefulWidget {
  const FeedbackCenterScreen({super.key});
  @override
  State<FeedbackCenterScreen> createState() => _FeedbackCenterScreenState();
}

class _FeedbackCenterScreenState extends State<FeedbackCenterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  int _rating = 0;
  String _selectedCategory = 'general';
  final _feedbackCtrl = TextEditingController();
  bool _isSubmitting = false;

  static const _categories = [
    {'id': 'general', 'label': 'General', 'emoji': '??'},
    {'id': 'streaming', 'label': 'Streaming', 'emoji': '??'},
    {'id': 'ui', 'label': 'UI/UX', 'emoji': '??'},
    {'id': 'performance', 'label': 'Performance', 'emoji': '?'},
    {'id': 'feature', 'label': 'Feature Request', 'emoji': '??'},
    {'id': 'bug', 'label': 'Bug Report', 'emoji': '??'},
  ];

  static final _previousFeedback = [
    _Feedback('Great app! Love the PK battle feature.', 5, 'streaming',
        DateTime.now().subtract(const Duration(days: 5)), 'Reviewed',),
    _Feedback('The gift animations are amazing!', 5, 'ui',
        DateTime.now().subtract(const Duration(days: 12)), 'Reviewed',),
    _Feedback('Please add screen sharing during live.', 4, 'feature',
        DateTime.now().subtract(const Duration(days: 20)), 'Under Review',),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _feedbackCtrl.dispose();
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
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('?? Feedback Center',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [Tab(text: 'Send Feedback'), Tab(text: 'My Feedback')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _SendFeedbackTab(
            rating: _rating,
            selectedCategory: _selectedCategory,
            feedbackCtrl: _feedbackCtrl,
            categories: _categories,
            isSubmitting: _isSubmitting,
            onRating: (r) => setState(() => _rating = r),
            onCategory: (c) => setState(() => _selectedCategory = c),
            onSubmit: _submit,
          ),
          _MyFeedbackTab(feedback: _previousFeedback),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_feedbackCtrl.text.trim().isEmpty || _rating == 0) {
      Get.snackbar('Required', 'Please add a rating and feedback message',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    _feedbackCtrl.clear();
    setState(() => _rating = 0);
    Get.snackbar(
        '? Thank You!', 'Your feedback has been submitted. We appreciate it!',
        backgroundColor: AppColors.success.withValues(alpha: 0.9),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),);
  }
}

class _SendFeedbackTab extends StatelessWidget {
  final int rating;
  final String selectedCategory;
  final TextEditingController feedbackCtrl;
  final List<Map<String, String>> categories;
  final bool isSubmitting;
  final Function(int) onRating;
  final Function(String) onCategory;
  final VoidCallback onSubmit;

  const _SendFeedbackTab(
      {required this.rating,
      required this.selectedCategory,
      required this.feedbackCtrl,
      required this.categories,
      required this.isSubmitting,
      required this.onRating,
      required this.onCategory,
      required this.onSubmit,});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Rating
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),),
          child: Column(children: [
            const Text('How would you rate SashLive?',
                style: TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,),),
            const SizedBox(height: 14),
            Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final filled = i < rating;
                  return GestureDetector(
                    onTap: () => onRating(i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                            filled
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            key: ValueKey(filled),
                            color: filled ? AppColors.coinGold : AppColors.grey,
                            size: 36,),
                      ),
                    ),
                  );
                }),),
            if (rating > 0) ...[
              const SizedBox(height: 8),
              Text(
                ['???', 'Poor', 'Fair', 'Good', 'Very Good', 'Excellent'][rating],
                style: TextStyle(
                    color: rating >= 4
                        ? AppColors.success
                        : rating >= 3
                            ? AppColors.warning
                            : AppColors.error,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,),
              ),
            ],
          ],),
        ),
        const SizedBox(height: 14),
        const Text('Category',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,),),
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: categories.map((c) {
              final sel = selectedCategory == c['id'];
              return GestureDetector(
                onTap: () => onCategory(c['id']!),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: sel ? Colors.transparent : AppColors.border,),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(c['emoji']!, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 5),
                    Text(c['label']!,
                        style: TextStyle(
                            color: sel ? Colors.white : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight:
                                sel ? FontWeight.w600 : FontWeight.w400,),),
                  ],),
                ),
              );
            }).toList(),),
        const SizedBox(height: 14),
        const Text('Your Feedback',
            style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,),),
        const SizedBox(height: 6),
        TextField(
          controller: feedbackCtrl,
          maxLines: 5,
          maxLength: 500,
          style: const TextStyle(color: AppColors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText:
                'Tell us what you think, what you love, or what could be better...',
            hintStyle: const TextStyle(color: AppColors.hintText),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),),
            counterStyle: const TextStyle(color: AppColors.grey),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: isSubmitting ? null : onSubmit,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              gradient: isSubmitting ? null : AppColors.primaryGradient,
              color: isSubmitting ? AppColors.border : null,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
                child: isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white,),)
                    : const Text('Submit Feedback',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,),),),
          ),
        ),
      ],),
    );
  }
}

class _MyFeedbackTab extends StatelessWidget {
  final List<_Feedback> feedback;
  const _MyFeedbackTab({required this.feedback});

  @override
  Widget build(BuildContext context) {
    if (feedback.isEmpty) {
      return const Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('??', style: TextStyle(fontSize: 48)),
        SizedBox(height: 12),
        Text('No feedback submitted yet',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),),
      ],),);
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: feedback.length,
      itemBuilder: (_, i) {
        final f = feedback[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Row(
                  children: List.generate(
                      5,
                      (j) => Icon(
                          j < f.rating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: AppColors.coinGold,
                          size: 14,),),),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: f.status == 'Reviewed'
                      ? AppColors.success.withValues(alpha: 0.12)
                      : AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(f.status,
                    style: TextStyle(
                        color: f.status == 'Reviewed'
                            ? AppColors.success
                            : AppColors.warning,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,),),
              ),
            ],),
            const SizedBox(height: 6),
            Text(f.message,
                style: const TextStyle(color: AppColors.white, fontSize: 13),),
            const SizedBox(height: 4),
            Text(_timeAgo(f.createdAt),
                style: const TextStyle(color: AppColors.grey, fontSize: 10),),
          ],),
        );
      },
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    return '${diff.inHours}h ago';
  }
}

class _Feedback {
  final String message, category, status;
  final int rating;
  final DateTime createdAt;
  const _Feedback(
      this.message, this.rating, this.category, this.createdAt, this.status,);
}

