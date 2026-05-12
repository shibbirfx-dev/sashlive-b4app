import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Help & Support Screen ----------------------------------------------------
class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});
  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  static const _faqs = [
    _FAQ(
      q: 'How do I start a live stream?',
      a: 'Tap the center camera button on the home screen, choose your stream type (Video Live, Audio Room, Party Room, etc.), set up your title and settings, then tap "Go Live".',
      category: 'Streaming',
    ),
    _FAQ(
      q: 'How do I earn coins?',
      a: 'You can earn coins by: receiving gifts during live streams, completing daily missions, daily check-in rewards, inviting friends, participating in events, and through the Creator Fund program.',
      category: 'Coins',
    ),
    _FAQ(
      q: 'How do I withdraw my earnings?',
      a: 'Go to Wallet ? Withdraw. You need a minimum of 100,000 diamonds (\$10 USD) to withdraw. Withdrawals are processed within 3-7 business days.',
      category: 'Earnings',
    ),
    _FAQ(
      q: 'What is the VIP system?',
      a: 'VIP membership gives you exclusive benefits like special badges, entry animations, priority in rooms, and more. There are 6 VIP levels from Bronze to Diamond.',
      category: 'VIP',
    ),
    _FAQ(
      q: 'How does the PK Battle work?',
      a: 'PK Battle is a 1v1 competition between two hosts. Viewers send gifts to support their favorite host. The host with more gifts at the end wins. PK battles last 5 minutes.',
      category: 'Streaming',
    ),
    _FAQ(
      q: 'How do I join a family?',
      a: 'Go to Profile ? Family, then browse available families and tap "Join". You can also create your own family. Families compete in weekly rankings.',
      category: 'Social',
    ),
    _FAQ(
      q: 'What is the Nobility system?',
      a: 'Nobility is a premium status system with 7 tiers (Baron to Emperor). Each tier gives exclusive privileges like special badges, entry animations, and priority access.',
      category: 'VIP',
    ),
    _FAQ(
      q: 'How do I report a user?',
      a: 'Long-press on any comment in a live stream, or go to a user\'s profile and tap the three-dot menu. Select "Report" and choose the reason.',
      category: 'Safety',
    ),
    _FAQ(
      q: 'How do I enable 2-factor authentication?',
      a: 'Go to Settings ? Account Settings ? Security ? Enable 2FA. You can use your phone number or email for verification.',
      category: 'Security',
    ),
    _FAQ(
      q: 'Why was my account suspended?',
      a: 'Accounts are suspended for violating our community guidelines. Common reasons include inappropriate content, spam, or fraudulent activity. Contact support to appeal.',
      category: 'Account',
    ),
    _FAQ(
      q: 'How do I delete my account?',
      a: 'Go to Settings ? scroll to bottom ? Delete Account. Note: This action is permanent and all your data will be deleted after 30 days.',
      category: 'Account',
    ),
    _FAQ(
      q: 'What are diamonds and how do I get them?',
      a: 'Diamonds are earned when viewers send you gifts during live streams. 10,000 diamonds = \$1 USD. You can withdraw diamonds once you reach the minimum threshold.',
      category: 'Earnings',
    ),
  ];

  static const _categories = [
    'All',
    'Streaming',
    'Coins',
    'Earnings',
    'VIP',
    'Social',
    'Safety',
    'Security',
    'Account',
  ];

  String _selectedCategory = 'All';
  final Set<int> _expanded = {};

  List<_FAQ> get _filtered {
    var list = _selectedCategory == 'All'
        ? _faqs
        : _faqs.where((f) => f.category == _selectedCategory).toList();
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((f) =>
              f.q.toLowerCase().contains(q) || f.a.toLowerCase().contains(q),)
          .toList();
    }
    return list;
  }

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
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
        title: const Text(
          'Help & Support',
          style: TextStyle(
              color: AppColors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',),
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
            Tab(text: 'FAQ'),
            Tab(text: 'Contact Us'),
            Tab(text: 'Report Bug'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _FAQTab(
            faqs: _filtered,
            categories: _categories,
            selectedCategory: _selectedCategory,
            searchCtrl: _searchCtrl,
            expanded: _expanded,
            onCategoryChange: (c) => setState(() => _selectedCategory = c),
            onSearch: (v) => setState(() => _searchQuery = v),
            onExpand: (i) => setState(() {
              if (_expanded.contains(i)) {
                _expanded.remove(i);
              } else {
                _expanded.add(i);
              }
            }),
          ),
          const _ContactTab(),
          const _ReportBugTab(),
        ],
      ),
    );
  }
}

// --- FAQ Tab ------------------------------------------------------------------
class _FAQTab extends StatelessWidget {
  final List<_FAQ> faqs;
  final List<String> categories;
  final String selectedCategory;
  final TextEditingController searchCtrl;
  final Set<int> expanded;
  final Function(String) onCategoryChange;
  final Function(String) onSearch;
  final Function(int) onExpand;

  const _FAQTab({
    required this.faqs,
    required this.categories,
    required this.selectedCategory,
    required this.searchCtrl,
    required this.expanded,
    required this.onCategoryChange,
    required this.onSearch,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: searchCtrl,
              style: const TextStyle(color: AppColors.white, fontSize: 14),
              onChanged: onSearch,
              decoration: const InputDecoration(
                hintText: 'Search FAQ...',
                hintStyle: TextStyle(color: AppColors.hintText, fontSize: 14),
                prefixIcon:
                    Icon(Icons.search_rounded, color: AppColors.grey, size: 18),
                border: InputBorder.none,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              ),
            ),
          ),
        ),
        // Category chips
        SizedBox(
          height: 44,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: categories.length,
            itemBuilder: (_, i) {
              final cat = categories[i];
              final sel = cat == selectedCategory;
              return GestureDetector(
                onTap: () => onCategoryChange(cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: sel ? AppColors.primaryGradient : null,
                    color: sel ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: sel ? Colors.transparent : AppColors.border,),
                  ),
                  child: Text(cat,
                      style: TextStyle(
                          color: sel ? Colors.white : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: sel ? FontWeight.w700 : FontWeight.w400,),),
                ),
              );
            },
          ),
        ),
        // FAQ list
        Expanded(
          child: faqs.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('??', style: TextStyle(fontSize: 48)),
                      SizedBox(height: 12),
                      Text('No results found',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 14,),),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                  itemCount: faqs.length,
                  itemBuilder: (_, i) {
                    final faq = faqs[i];
                    final isExpanded = expanded.contains(i);
                    return GestureDetector(
                      onTap: () => onExpand(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isExpanded
                              ? AppColors.primary.withValues(alpha: 0.06)
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isExpanded
                                ? AppColors.primary.withValues(alpha: 0.3)
                                : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(children: [
                                Expanded(
                                  child: Text(faq.q,
                                      style: TextStyle(
                                          color: isExpanded
                                              ? AppColors.primary
                                              : AppColors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,),),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up_rounded
                                      : Icons.keyboard_arrow_down_rounded,
                                  color: isExpanded
                                      ? AppColors.primary
                                      : AppColors.grey,
                                  size: 20,
                                ),
                              ],),
                            ),
                            if (isExpanded)
                              Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 0, 14, 14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Divider(
                                        color: AppColors.border, height: 1,),
                                    const SizedBox(height: 10),
                                    Text(faq.a,
                                        style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13,
                                            height: 1.5,),),
                                    const SizedBox(height: 10),
                                    const Row(children: [
                                      Text('Was this helpful?',
                                          style: TextStyle(
                                              color: AppColors.grey,
                                              fontSize: 12,),),
                                      SizedBox(width: 10),
                                      _HelpBtn(
                                          icon: Icons.thumb_up_rounded,
                                          label: 'Yes',
                                          color: AppColors.success,),
                                      SizedBox(width: 8),
                                      _HelpBtn(
                                          icon: Icons.thumb_down_rounded,
                                          label: 'No',
                                          color: AppColors.error,),
                                    ],),
                                  ],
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
    );
  }
}

class _HelpBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _HelpBtn(
      {required this.icon, required this.label, required this.color,});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.snackbar('Thanks!', 'Your feedback helps us improve',
          backgroundColor: AppColors.success.withValues(alpha: 0.9),
          colorText: Colors.white,
          duration: const Duration(seconds: 2),),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 12),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 11, fontWeight: FontWeight.w600,),),
        ],),
      ),
    );
  }
}

// --- Contact Tab --------------------------------------------------------------
class _ContactTab extends StatelessWidget {
  const _ContactTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Live chat
        _ContactCard(
          icon: Icons.chat_rounded,
          title: 'Live Chat Support',
          subtitle: 'Chat with our support team in real-time',
          badge: 'Online',
          badgeColor: AppColors.success,
          gradient: const [Color(0xFF11998E), Color(0xFF38EF7D)],
          onTap: () => Get.snackbar(
              '?? Connecting...', 'Connecting you to a support agent',
              backgroundColor: AppColors.info, colorText: Colors.white,),
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.email_rounded,
          title: 'Email Support',
          subtitle: 'support@sashlive.com\nResponse within 24 hours',
          badge: '24h',
          badgeColor: AppColors.warning,
          gradient: const [Color(0xFF6A11CB), Color(0xFF2575FC)],
          onTap: () => Get.snackbar('?? Email', 'Opening email client...',
              backgroundColor: AppColors.info, colorText: Colors.white,),
        ),
        const SizedBox(height: 12),
        _ContactCard(
          icon: Icons.forum_rounded,
          title: 'Community Forum',
          subtitle: 'Get help from the SashLive community',
          badge: null,
          badgeColor: null,
          gradient: const [Color(0xFFFF4D8D), Color(0xFFFF8C42)],
          onTap: () {},
        ),
        const SizedBox(height: 20),
        const Text('Response Times',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 10),
        ...[
          const _ResponseTime(
              'Live Chat', 'Under 5 minutes', AppColors.success,),
          const _ResponseTime('Email', 'Within 24 hours', AppColors.warning),
          const _ResponseTime('Forum', 'Community-based', AppColors.info),
        ].map((r) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                Text(r.channel,
                    style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,),),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: r.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(r.time,
                      style: TextStyle(
                          color: r.color,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,),),
                ),
              ],),
            ),),
      ],
    );
  }
}

class _ResponseTime {
  final String channel;
  final String time;
  final Color color;
  const _ResponseTime(this.channel, this.time, this.color);
}

class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final Color? badgeColor;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,),),
                const SizedBox(height: 3),
                Text(subtitle,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,),),
              ],
            ),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(badge!,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,),),
            ),
        ],),
      ),
    );
  }
}

// --- Report Bug Tab -----------------------------------------------------------
class _ReportBugTab extends StatefulWidget {
  const _ReportBugTab();
  @override
  State<_ReportBugTab> createState() => _ReportBugTabState();
}

class _ReportBugTabState extends State<_ReportBugTab> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _selectedType = 'crash';
  bool _includeLog = true;
  bool _isSubmitting = false;

  static const _bugTypes = [
    {'id': 'crash', 'label': 'App Crash', 'icon': '??'},
    {'id': 'ui', 'label': 'UI Issue', 'icon': '???'},
    {'id': 'stream', 'label': 'Stream Issue', 'icon': '??'},
    {'id': 'payment', 'label': 'Payment Issue', 'icon': '??'},
    {'id': 'account', 'label': 'Account Issue', 'icon': '??'},
    {'id': 'other', 'label': 'Other', 'icon': '?'},
  ];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border:
                  Border.all(color: AppColors.warning.withValues(alpha: 0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.bug_report_rounded,
                  color: AppColors.warning, size: 18,),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Help us improve SashLive by reporting bugs. Your report will be reviewed by our engineering team.',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,),
                ),
              ),
            ],),
          ),
          const SizedBox(height: 16),
          const _FormLabel('Bug Type'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _bugTypes.map((t) {
              final sel = _selectedType == t['id'];
              return GestureDetector(
                onTap: () => setState(() => _selectedType = t['id']!),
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
                    Text(t['icon']!, style: const TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(t['label']!,
                        style: TextStyle(
                            color: sel ? Colors.white : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight:
                                sel ? FontWeight.w600 : FontWeight.w400,),),
                  ],),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const _FormLabel('Title'),
          const SizedBox(height: 6),
          _StyledInput(
              controller: _titleCtrl, hint: 'Brief description of the bug...',),
          const SizedBox(height: 12),
          const _FormLabel('Description'),
          const SizedBox(height: 6),
          _StyledInput(
            controller: _descCtrl,
            hint:
                'Describe what happened, what you expected, and steps to reproduce...',
            maxLines: 5,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(children: [
              const Icon(Icons.description_rounded,
                  color: AppColors.grey, size: 18,),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Include diagnostic logs',
                        style: TextStyle(
                            color: AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,),),
                    Text('Helps us identify the issue faster',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 11,),),
                  ],
                ),
              ),
              Switch(
                value: _includeLog,
                onChanged: (v) => setState(() => _includeLog = v),
                activeThumbColor: AppColors.primary,
              ),
            ],),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _isSubmitting ? null : _submit,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                gradient: _isSubmitting ? null : AppColors.primaryGradient,
                color: _isSubmitting ? AppColors.border : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white,),)
                    : const Text('Submit Bug Report',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,),),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_titleCtrl.text.trim().isEmpty) {
      Get.snackbar('Error', 'Please add a title',
          backgroundColor: AppColors.error, colorText: Colors.white,);
      return;
    }
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    Get.snackbar(
      '? Report Submitted!',
      'Thank you! Our team will review your report.',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
    _titleCtrl.clear();
    _descCtrl.clear();
  }
}

class _FormLabel extends StatelessWidget {
  final String text;
  const _FormLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text,
      style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,),);
}

class _StyledInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _StyledInput(
      {required this.controller, required this.hint, this.maxLines = 1,});

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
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
        ),
      );
}

class _FAQ {
  final String q;
  final String a;
  final String category;
  const _FAQ({required this.q, required this.a, required this.category});
}

