import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Content Guidelines Screen ------------------------------------------------
class ContentGuidelinesScreen extends StatefulWidget {
  const ContentGuidelinesScreen({super.key});
  @override
  State<ContentGuidelinesScreen> createState() =>
      _ContentGuidelinesScreenState();
}

class _ContentGuidelinesScreenState extends State<ContentGuidelinesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final Set<int> _expanded = {};

  static const _sections = [
    _GuideSection(
      title: '?? Age & Maturity',
      color: Color(0xFFFF4D8D),
      rules: [
        _Rule(
            'Minimum Age',
            'You must be at least 18 years old to use SashLive. Users under 18 will be permanently banned.',
            false,),
        _Rule(
            'Age Verification',
            'We may require age verification at any time. Providing false age information is a violation.',
            false,),
        _Rule(
            'Mature Content',
            'Sexually explicit content is strictly prohibited. Suggestive content must be clearly labeled.',
            false,),
      ],
    ),
    _GuideSection(
      title: '??? Live Streaming',
      color: Color(0xFFFF8C42),
      rules: [
        _Rule(
            'Appropriate Content',
            'All live streams must be appropriate for a general audience unless clearly marked as mature.',
            true,),
        _Rule(
            'No Illegal Activities',
            'Streaming illegal activities, drug use, or violence is strictly prohibited.',
            false,),
        _Rule(
            'Respect Viewers',
            'Treat all viewers with respect. Harassment, bullying, or discrimination is not tolerated.',
            true,),
        _Rule(
            'Copyright',
            'Do not stream copyrighted content without permission. This includes music, movies, and games.',
            true,),
        _Rule(
            'Authentic Identity',
            'Do not impersonate other creators, celebrities, or public figures.',
            false,),
      ],
    ),
    _GuideSection(
      title: '?? Chat & Comments',
      color: Color(0xFF2575FC),
      rules: [
        _Rule(
            'No Hate Speech',
            'Content that promotes hatred based on race, religion, gender, or other characteristics is banned.',
            false,),
        _Rule(
            'No Spam',
            'Sending repetitive messages, links, or promotional content is not allowed.',
            true,),
        _Rule(
            'No Threats',
            'Threatening or intimidating other users will result in immediate account suspension.',
            false,),
        _Rule(
            'Language',
            'Excessive profanity or offensive language may result in a warning or ban.',
            true,),
      ],
    ),
    _GuideSection(
      title: '?? Gifts & Transactions',
      color: Color(0xFFFFD700),
      rules: [
        _Rule(
            'No Fraud',
            'Fraudulent transactions, chargebacks, or payment manipulation will result in permanent ban.',
            false,),
        _Rule(
            'No Solicitation',
            'Hosts may not directly solicit gifts or pressure viewers to send gifts.',
            true,),
        _Rule(
            'Fair Play',
            'Using bots or automated systems to send gifts or inflate metrics is prohibited.',
            false,),
        _Rule(
            'Refund Policy',
            'Coins and gifts are non-refundable once sent. Please review before sending.',
            true,),
      ],
    ),
    _GuideSection(
      title: '?? Privacy & Safety',
      color: Color(0xFF11998E),
      rules: [
        _Rule(
            'Personal Information',
            'Do not share personal information of others without their consent.',
            false,),
        _Rule(
            'Doxxing',
            'Sharing someone\'s private information (address, phone, etc.) is strictly prohibited.',
            false,),
        _Rule(
            'Recording',
            'Recording other users\' streams without permission may violate privacy laws.',
            true,),
        _Rule(
            'Stalking',
            'Persistent unwanted contact or following of other users is not tolerated.',
            false,),
      ],
    ),
    _GuideSection(
      title: '?? Enforcement',
      color: Color(0xFF9C27B0),
      rules: [
        _Rule(
            'Warnings',
            'First-time minor violations may receive a warning with no further action.',
            true,),
        _Rule(
            'Temporary Ban',
            'Repeated violations or moderate offenses may result in a temporary ban (1-30 days).',
            true,),
        _Rule(
            'Permanent Ban',
            'Severe violations or repeated offenses will result in permanent account termination.',
            false,),
        _Rule(
            'Appeals',
            'You may appeal any enforcement action through our support system within 30 days.',
            true,),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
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
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon:
              const Icon(Icons.arrow_back_ios_rounded, color: AppColors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('?? Community Guidelines',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.grey,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [Tab(text: 'Guidelines'), Tab(text: 'Violations')],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _GuidelinesTab(
            sections: _sections,
            expanded: _expanded,
            onToggle: (i) => setState(() {
              if (_expanded.contains(i)) {
                _expanded.remove(i);
              } else {
                _expanded.add(i);
              }
            }),
          ),
          const _ViolationsTab(),
        ],
      ),
    );
  }
}

class _GuidelinesTab extends StatelessWidget {
  final List<_GuideSection> sections;
  final Set<int> expanded;
  final Function(int) onToggle;
  const _GuidelinesTab(
      {required this.sections, required this.expanded, required this.onToggle,});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: const Row(children: [
            Icon(Icons.info_rounded, color: AppColors.info, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'These guidelines help keep SashLive safe and enjoyable for everyone. Violations may result in warnings, temporary bans, or permanent account termination.',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 12, height: 1.4,),
              ),
            ),
          ],),
        ),
        const SizedBox(height: 14),
        ...sections.asMap().entries.map((e) {
          final i = e.key;
          final section = e.value;
          final isExpanded = expanded.contains(i);
          return GestureDetector(
            onTap: () => onToggle(i),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isExpanded
                    ? section.color.withValues(alpha: 0.06)
                    : AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isExpanded
                      ? section.color.withValues(alpha: 0.3)
                      : AppColors.border,
                  width: isExpanded ? 1.5 : 1,
                ),
              ),
              child: Column(children: [
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    Text(section.title,
                        style: TextStyle(
                            color: isExpanded ? section.color : AppColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,),),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2,),
                      decoration: BoxDecoration(
                        color: section.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('${section.rules.length} rules',
                          style: TextStyle(
                              color: section.color,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,),),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: isExpanded ? section.color : AppColors.grey,
                      size: 20,
                    ),
                  ],),
                ),
                if (isExpanded)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(children: [
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 10),
                      ...section.rules.map((rule) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 20,
                                    height: 20,
                                    margin:
                                        const EdgeInsets.only(top: 1, right: 8),
                                    decoration: BoxDecoration(
                                      color: rule.isAllowed
                                          ? AppColors.success
                                              .withValues(alpha: 0.15)
                                          : AppColors.error
                                              .withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      rule.isAllowed
                                          ? Icons.check_rounded
                                          : Icons.close_rounded,
                                      color: rule.isAllowed
                                          ? AppColors.success
                                          : AppColors.error,
                                      size: 12,
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(rule.title,
                                              style: const TextStyle(
                                                  color: AppColors.white,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,),),
                                          const SizedBox(height: 2),
                                          Text(rule.desc,
                                              style: const TextStyle(
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontSize: 11,
                                                  height: 1.4,),),
                                        ],),
                                  ),
                                ],),
                          ),),
                    ],),
                  ),
              ],),
            ),
          );
        }),
      ],
    );
  }
}

class _ViolationsTab extends StatelessWidget {
  const _ViolationsTab();

  @override
  Widget build(BuildContext context) {
    final violations = [
      const _Violation('Warning', 'Minor first-time violations',
          AppColors.warning, '⚠️', 'No restrictions',),
      const _Violation('Chat Mute', 'Repeated spam or mild harassment',
          AppColors.warning, '🔇', '1-24 hours',),
      const _Violation('Stream Ban', 'Inappropriate content during stream',
          AppColors.error, '🚫', '1-7 days',),
      const _Violation('Temp Ban', 'Moderate violations or repeated offenses',
          AppColors.error, '⛔', '1-30 days',),
      const _Violation('Perm Ban', 'Severe violations or illegal activity',
          Color(0xFF8B0000), '🔴', 'Permanent',),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        const Text('Enforcement Levels',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,),),
        const SizedBox(height: 10),
        ...violations.map((v) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: v.color.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: v.color.withValues(alpha: 0.3)),
              ),
              child: Row(children: [
                Text(v.emoji, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(v.name,
                            style: TextStyle(
                                color: v.color,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,),),
                        Text(v.desc,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11,),),
                      ],),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: v.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(v.duration,
                      style: TextStyle(
                          color: v.color,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,),),
                ),
              ],),
            ),),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('?? How to Appeal',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,),),
                SizedBox(height: 8),
                Text(
                  '1. Go to Settings ? Help & Support\n2. Select "Appeal a Decision"\n3. Provide your account details and reason\n4. Our team will review within 3-5 business days',
                  style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,),
                ),
              ],),
        ),
      ],
    );
  }
}

class _GuideSection {
  final String title;
  final Color color;
  final List<_Rule> rules;
  const _GuideSection(
      {required this.title, required this.color, required this.rules,});
}

class _Rule {
  final String title, desc;
  final bool isAllowed;
  const _Rule(this.title, this.desc, this.isAllowed);
}

class _Violation {
  final String name, desc, emoji, duration;
  final Color color;
  const _Violation(this.name, this.desc, this.color, this.emoji, this.duration);
}

