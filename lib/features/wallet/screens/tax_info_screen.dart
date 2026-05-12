import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Tax Info Screen ----------------------------------------------------------
class TaxInfoScreen extends StatefulWidget {
  const TaxInfoScreen({super.key});
  @override
  State<TaxInfoScreen> createState() => _TaxInfoScreenState();
}

class _TaxInfoScreenState extends State<TaxInfoScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  bool _hasTaxInfo = false;
  String _taxType = 'individual';
  final _nameCtrl = TextEditingController();
  final _taxIdCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  String _selectedCountry = 'United States';
  bool _isSubmitting = false;

  static const _countries = [
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
    'Germany',
    'France',
    'Japan',
    'Brazil',
    'India',
    'Philippines',
    'Indonesia',
    'South Korea',
    'Mexico',
    'Spain',
    'Italy',
  ];

  static const _taxTypes = [
    {
      'id': 'individual',
      'label': 'Individual',
      'desc': 'Personal income tax (W-9/W-8BEN)',
      'icon': Icons.person_rounded,
    },
    {
      'id': 'business',
      'label': 'Business',
      'desc': 'Business entity tax (W-9/W-8BEN-E)',
      'icon': Icons.business_rounded,
    },
  ];

  // Mock tax documents
  static final _documents = [
    _TaxDoc(
      '2025 Annual Statement',
      'Jan 1 - Dec 31, 2025',
      '\$1,247.80',
      'Available',
      DateTime(2026, 1, 31),
    ),
    _TaxDoc(
      '2024 Annual Statement',
      'Jan 1 - Dec 31, 2024',
      '\$892.40',
      'Available',
      DateTime(2025, 1, 31),
    ),
    _TaxDoc(
      'Q4 2025 Summary',
      'Oct 1 - Dec 31, 2025',
      '\$312.50',
      'Available',
      DateTime(2026, 1, 15),
    ),
    _TaxDoc(
      'Q3 2025 Summary',
      'Jul 1 - Sep 30, 2025',
      '\$289.30',
      'Available',
      DateTime(2025, 10, 15),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _nameCtrl.dispose();
    _taxIdCtrl.dispose();
    _addressCtrl.dispose();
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
          'Tax Information',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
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
            Tab(text: 'My Info'),
            Tab(text: 'Documents'),
            Tab(text: 'FAQ'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _TaxInfoTab(
            hasTaxInfo: _hasTaxInfo,
            taxType: _taxType,
            nameCtrl: _nameCtrl,
            taxIdCtrl: _taxIdCtrl,
            addressCtrl: _addressCtrl,
            selectedCountry: _selectedCountry,
            countries: _countries,
            taxTypes: _taxTypes,
            isSubmitting: _isSubmitting,
            onTaxTypeChange: (t) => setState(() => _taxType = t),
            onCountryChange: (c) => setState(() => _selectedCountry = c),
            onSubmit: _submit,
          ),
          _DocumentsTab(documents: _documents),
          const _TaxFaqTab(),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty || _taxIdCtrl.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please fill in all required fields',
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
      return;
    }
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _hasTaxInfo = true;
    });
    Get.snackbar(
      '✅ Tax Info Saved',
      'Your tax information has been submitted',
      backgroundColor: AppColors.success.withValues(alpha: 0.9),
      colorText: Colors.white,
    );
  }
}

class _TaxInfoTab extends StatelessWidget {
  final bool hasTaxInfo, isSubmitting;
  final String taxType, selectedCountry;
  final TextEditingController nameCtrl, taxIdCtrl, addressCtrl;
  final List<String> countries;
  final List<Map<String, dynamic>> taxTypes;
  final Function(String) onTaxTypeChange, onCountryChange;
  final VoidCallback onSubmit;

  const _TaxInfoTab({
    required this.hasTaxInfo,
    required this.taxType,
    required this.nameCtrl,
    required this.taxIdCtrl,
    required this.addressCtrl,
    required this.selectedCountry,
    required this.countries,
    required this.taxTypes,
    required this.isSubmitting,
    required this.onTaxTypeChange,
    required this.onCountryChange,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Status
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: hasTaxInfo
                ? AppColors.success.withValues(alpha: 0.08)
                : AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasTaxInfo
                  ? AppColors.success.withValues(alpha: 0.3)
                  : AppColors.warning.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                hasTaxInfo ? Icons.check_circle_rounded : Icons.warning_rounded,
                color: hasTaxInfo ? AppColors.success : AppColors.warning,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasTaxInfo ? 'Tax Info Submitted' : 'Tax Info Required',
                      style: TextStyle(
                        color:
                            hasTaxInfo ? AppColors.success : AppColors.warning,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      hasTaxInfo
                          ? 'Your tax information is on file'
                          : 'Required for withdrawals over \$600/year',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Tax type
        const _FieldLabel('Tax Entity Type'),
        const SizedBox(height: 8),
        ...taxTypes.map((t) {
          final sel = taxType == t['id'];
          return GestureDetector(
            onTap: () => onTaxTypeChange(t['id'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: sel
                    ? AppColors.primary.withValues(alpha: 0.08)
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
                  Icon(
                    t['icon'] as IconData,
                    color: sel ? AppColors.primary : AppColors.grey,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t['label'] as String,
                          style: TextStyle(
                            color: sel ? AppColors.primary : AppColors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          t['desc'] as String,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (sel)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),

        // Form fields
        const _FieldLabel('Legal Name *'),
        const SizedBox(height: 6),
        _Input(
          controller: nameCtrl,
          hint: 'Full legal name as on tax documents...',
        ),
        const SizedBox(height: 10),
        const _FieldLabel('Tax ID / SSN / EIN *'),
        const SizedBox(height: 6),
        _Input(
          controller: taxIdCtrl,
          hint: 'XXX-XX-XXXX',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 10),
        const _FieldLabel('Address'),
        const SizedBox(height: 6),
        _Input(
          controller: addressCtrl,
          hint: 'Street address, city, state, zip...',
          maxLines: 2,
        ),
        const SizedBox(height: 10),
        const _FieldLabel('Country'),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: () => _showCountryPicker(context),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.flag_rounded, color: AppColors.grey, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    selectedCountry,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.grey,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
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
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Submit Tax Information',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCountryPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A1A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  const Text(
                    'Select Country',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Get.back(),
                    child:
                        const Icon(Icons.close_rounded, color: AppColors.grey),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: countries.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(
                    countries[i],
                    style: TextStyle(
                      color: selectedCountry == countries[i]
                          ? AppColors.primary
                          : AppColors.white,
                    ),
                  ),
                  trailing: selectedCountry == countries[i]
                      ? const Icon(
                          Icons.check_rounded,
                          color: AppColors.primary,
                          size: 18,
                        )
                      : null,
                  onTap: () {
                    onCountryChange(countries[i]);
                    Get.back();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  final List<_TaxDoc> documents;
  const _DocumentsTab({required this.documents});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.info.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_rounded, color: AppColors.info, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tax documents are generated annually. You may need these for your tax filings.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...documents.map(
          (doc) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.description_rounded,
                    color: AppColors.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.title,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        doc.period,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        'Total: ${doc.amount}',
                        style: const TextStyle(
                          color: AppColors.success,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => Get.snackbar(
                    '⬇️ Downloading...',
                    'Preparing ${doc.title}',
                    backgroundColor: AppColors.info,
                    colorText: Colors.white,
                  ),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.download_rounded,
                          color: AppColors.primary,
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'PDF',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TaxFaqTab extends StatelessWidget {
  const _TaxFaqTab();

  @override
  Widget build(BuildContext context) {
    final faqs = [
      const _TaxFaq(
        'When do I need to provide tax info?',
        'You must provide tax information if you earn more than \$600 USD in a calendar year from SashLive.',
      ),
      const _TaxFaq(
        'What forms do I need?',
        'US residents need a W-9 form. Non-US residents need a W-8BEN (individuals) or W-8BEN-E (entities).',
      ),
      const _TaxFaq(
        'Is my tax info secure?',
        'Yes. All tax information is encrypted using bank-level security and is only used for tax reporting purposes.',
      ),
      const _TaxFaq(
        'When are tax documents available?',
        'Annual tax statements are available by January 31st of the following year.',
      ),
      const _TaxFaq(
        'Do I need to pay taxes on gifts?',
        'Gift income may be taxable depending on your country. Consult a tax professional for advice specific to your situation.',
      ),
      const _TaxFaq(
        'What is the withholding rate?',
        'For non-US residents without a tax treaty, we may withhold 30% of earnings. Tax treaties may reduce this rate.',
      ),
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: faqs.length,
      itemBuilder: (_, i) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              faqs[i].question,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              faqs[i].answer,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  const _Input({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(color: AppColors.white),
        decoration: InputDecoration(
          hintText: hint,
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
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      );
}

class _TaxDoc {
  final String title, period, amount, status;
  final DateTime availableDate;
  const _TaxDoc(
    this.title,
    this.period,
    this.amount,
    this.status,
    this.availableDate,
  );
}

class _TaxFaq {
  final String question, answer;
  const _TaxFaq(this.question, this.answer);
}
