import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Bank Accounts Screen -----------------------------------------------------
class BankAccountsScreen extends StatefulWidget {
  const BankAccountsScreen({super.key});
  @override
  State<BankAccountsScreen> createState() => _BankAccountsScreenState();
}

class _BankAccountsScreenState extends State<BankAccountsScreen> {
  final _accounts = <_BankAccount>[
    _BankAccount(
        id: '1',
        bankName: 'Chase Bank',
        accountType: 'Checking',
        last4: '4521',
        isDefault: true,
        addedAt: DateTime.now().subtract(const Duration(days: 30)),),
    _BankAccount(
        id: '2',
        bankName: 'PayPal',
        accountType: 'Digital Wallet',
        last4: '8834',
        isDefault: false,
        addedAt: DateTime.now().subtract(const Duration(days: 10)),),
  ];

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
        title: const Text('?? Bank Accounts',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        actions: [
          GestureDetector(
            onTap: () => _showAddSheet(context),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(16),),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text('Add',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,),),
              ],),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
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
              Icon(Icons.security_rounded, color: AppColors.warning, size: 18),
              SizedBox(width: 8),
              Expanded(
                  child: Text(
                      'Your bank information is encrypted and stored securely. We never share your financial data.',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          height: 1.4,),),),
            ],),
          ),
          const SizedBox(height: 14),
          ..._accounts.map((acc) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: acc.isDefault
                      ? AppColors.primary.withValues(alpha: 0.06)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: acc.isDefault
                          ? AppColors.primary.withValues(alpha: 0.3)
                          : AppColors.border,),
                ),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: acc.isDefault
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.account_balance_rounded,
                        color:
                            acc.isDefault ? AppColors.primary : AppColors.grey,
                        size: 22,),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Row(children: [
                          Text(acc.bankName,
                              style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,),),
                          if (acc.isDefault) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2,),
                              decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(6),),
                              child: const Text('Default',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,),),
                            ),
                          ],
                        ],),
                        Text('${acc.accountType} · ****${acc.last4}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11,),),
                      ],),),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded,
                        color: AppColors.grey, size: 20,),
                    color: AppColors.surface,
                    onSelected: (v) {
                      if (v == 'default') {
                        setState(() {
                          for (var a in _accounts) {
                            a.isDefault = false;
                          }
                          acc.isDefault = true;
                        });
                      } else if (v == 'remove') {
                        setState(() => _accounts.remove(acc));
                      }
                    },
                    itemBuilder: (_) => [
                      if (!acc.isDefault)
                        const PopupMenuItem(
                            value: 'default',
                            child: Text('Set as Default',
                                style: TextStyle(color: Colors.white),),),
                      const PopupMenuItem(
                          value: 'remove',
                          child: Text('Remove',
                              style: TextStyle(color: AppColors.error),),),
                    ],
                  ),
                ],),
              ),),
          if (_accounts.isEmpty)
            Center(
              child: Column(children: [
                const SizedBox(height: 40),
                const Icon(Icons.account_balance_rounded,
                    color: AppColors.grey, size: 56,),
                const SizedBox(height: 12),
                const Text('No bank accounts added',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 14,),),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => _showAddSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12,),
                    decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(24),),
                    child: const Text('Add Bank Account',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700,),),
                  ),
                ),
              ],),
            ),
        ],
      ),
    );
  }

  void _showAddSheet(BuildContext context) {
    final bankCtrl = TextEditingController();
    final accountCtrl = TextEditingController();
    final routingCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
          decoration: const BoxDecoration(
              color: Color(0xFF1A1A1A),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2),),),),
                const SizedBox(height: 16),
                const Text('Add Bank Account',
                    style: TextStyle(
                        color: AppColors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',),),
                const SizedBox(height: 14),
                _Input(
                    controller: bankCtrl,
                    hint: 'Bank name...',
                    label: 'Bank Name',),
                const SizedBox(height: 10),
                _Input(
                    controller: accountCtrl,
                    hint: 'Account number...',
                    label: 'Account Number',
                    keyboardType: TextInputType.number,),
                const SizedBox(height: 10),
                _Input(
                    controller: routingCtrl,
                    hint: 'Routing number...',
                    label: 'Routing Number',
                    keyboardType: TextInputType.number,),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () {
                    if (bankCtrl.text.isNotEmpty) {
                      setState(() => _accounts.add(_BankAccount(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            bankName: bankCtrl.text,
                            accountType: 'Checking',
                            last4: accountCtrl.text.length >= 4
                                ? accountCtrl.text
                                    .substring(accountCtrl.text.length - 4)
                                : '0000',
                            isDefault: _accounts.isEmpty,
                            addedAt: DateTime.now(),
                          ),),);
                      Get.back();
                      Get.snackbar(
                          '? Added!', 'Bank account added successfully',
                          backgroundColor:
                              AppColors.success.withValues(alpha: 0.9),
                          colorText: Colors.white,);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),),
                    child: const Center(
                        child: Text('Add Account',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,),),),
                  ),
                ),
              ],),
        ),
      ),
    );
  }
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint, label;
  final TextInputType? keyboardType;
  const _Input(
      {required this.controller,
      required this.hint,
      required this.label,
      this.keyboardType,});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,),),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(color: AppColors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.hintText),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.primary),),
          ),
        ),
      ],);
}

class _BankAccount {
  final String id, bankName, accountType, last4;
  bool isDefault;
  final DateTime addedAt;
  _BankAccount(
      {required this.id,
      required this.bankName,
      required this.accountType,
      required this.last4,
      required this.isDefault,
      required this.addedAt,});
}

