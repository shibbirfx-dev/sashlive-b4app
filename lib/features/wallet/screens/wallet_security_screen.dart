import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Wallet Security Screen ---------------------------------------------------
class WalletSecurityScreen extends StatefulWidget {
  const WalletSecurityScreen({super.key});
  @override
  State<WalletSecurityScreen> createState() => _WalletSecurityScreenState();
}

class _WalletSecurityScreenState extends State<WalletSecurityScreen> {
  bool _pinEnabled = false;
  bool _biometricEnabled = false;
  bool _withdrawalConfirm = true;
  bool _largeTransactionAlert = true;
  int _dailyLimit = 50000;
  bool _showSetPin = false;
  final List<String> _pin = [];
  final List<String> _confirmPin = [];
  bool _isConfirming = false;

  static const _limitOptions = [10000, 25000, 50000, 100000, 500000];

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
          '\uD83D\uDD12 Wallet Security',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            fontFamily: 'Poppins',
          ),
        ),
      ),
      body: _showSetPin
          ? _PinSetupView(
              pin: _pin,
              confirmPin: _confirmPin,
              isConfirming: _isConfirming,
              onDigit: _onPinDigit,
              onDelete: _onPinDelete,
              onCancel: () => setState(() {
                _showSetPin = false;
                _pin.clear();
                _confirmPin.clear();
                _isConfirming = false;
              }),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              children: [
                // Security status
                _SecurityStatusCard(
                  pinEnabled: _pinEnabled,
                  biometricEnabled: _biometricEnabled,
                ),
                const SizedBox(height: 16),

                // PIN section
                const _SectionHeader('PIN Protection'),
                _SecurityTile(
                  icon: Icons.pin_rounded,
                  title: 'Payment PIN',
                  subtitle: _pinEnabled
                      ? 'PIN is set and active'
                      : 'Require PIN for transactions',
                  trailing: Switch(
                    value: _pinEnabled,
                    onChanged: (v) {
                      if (v) {
                        setState(() => _showSetPin = true);
                      } else {
                        setState(() => _pinEnabled = false);
                      }
                    },
                    activeThumbColor: AppColors.primary,
                  ),
                ),
                if (_pinEnabled)
                  _SecurityTile(
                    icon: Icons.refresh_rounded,
                    title: 'Change PIN',
                    subtitle: 'Update your payment PIN',
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.grey,
                    ),
                    onTap: () => setState(() {
                      _showSetPin = true;
                      _pin.clear();
                      _confirmPin.clear();
                      _isConfirming = false;
                    }),
                  ),
                const SizedBox(height: 12),

                // Biometric
                const _SectionHeader('Biometric Authentication'),
                _SecurityTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Fingerprint / Face ID',
                  subtitle: 'Use biometrics for quick access',
                  trailing: Switch(
                    value: _biometricEnabled,
                    onChanged: (v) {
                      setState(() => _biometricEnabled = v);
                      if (v) {
                        Get.snackbar(
                          'Biometrics Enabled',
                          'You can now use fingerprint/Face ID',
                          backgroundColor:
                              AppColors.success.withValues(alpha: 0.9),
                          colorText: Colors.white,
                        );
                      }
                    },
                    activeThumbColor: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),

                // Transaction settings
                const _SectionHeader('Transaction Settings'),
                _SecurityTile(
                  icon: Icons.account_balance_rounded,
                  title: 'Withdrawal Confirmation',
                  subtitle: 'Require extra confirmation for withdrawals',
                  trailing: Switch(
                    value: _withdrawalConfirm,
                    onChanged: (v) => setState(() => _withdrawalConfirm = v),
                    activeThumbColor: AppColors.primary,
                  ),
                ),
                _SecurityTile(
                  icon: Icons.notifications_rounded,
                  title: 'Large Transaction Alert',
                  subtitle: 'Get notified for transactions over 10,000 coins',
                  trailing: Switch(
                    value: _largeTransactionAlert,
                    onChanged: (v) =>
                        setState(() => _largeTransactionAlert = v),
                    activeThumbColor: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 12),

                // Daily limit
                const _SectionHeader('Daily Spending Limit'),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Daily Limit',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.monetization_on_rounded,
                                color: AppColors.coinGold,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _fmt(_dailyLimit),
                                style: const TextStyle(
                                  color: AppColors.coinGold,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _limitOptions.map((limit) {
                          final sel = _dailyLimit == limit;
                          return GestureDetector(
                            onTap: () => setState(() => _dailyLimit = limit),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                gradient:
                                    sel ? AppColors.primaryGradient : null,
                                color: sel ? null : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel
                                      ? Colors.transparent
                                      : AppColors.border,
                                ),
                              ),
                              child: Text(
                                _fmt(limit),
                                style: TextStyle(
                                  color: sel
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight:
                                      sel ? FontWeight.w700 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Trusted devices
                const _SectionHeader('Trusted Devices'),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Column(
                    children: [
                      _DeviceTile(
                        name: 'This Device',
                        model: 'Android \u2022 Current',
                        isCurrent: true,
                      ),
                      Divider(color: AppColors.border, height: 16),
                      _DeviceTile(
                        name: 'iPhone 14 Pro',
                        model: 'iOS \u2022 Last used 3 days ago',
                        isCurrent: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  void _onPinDigit(String digit) {
    HapticFeedback.lightImpact();
    if (!_isConfirming) {
      if (_pin.length < 6) {
        setState(() => _pin.add(digit));
        if (_pin.length == 6) {
          Future.delayed(const Duration(milliseconds: 300), () {
            setState(() => _isConfirming = true);
          });
        }
      }
    } else {
      if (_confirmPin.length < 6) {
        setState(() => _confirmPin.add(digit));
        if (_confirmPin.length == 6) {
          Future.delayed(const Duration(milliseconds: 300), () {
            if (_pin.join() == _confirmPin.join()) {
              setState(() {
                _pinEnabled = true;
                _showSetPin = false;
                _pin.clear();
                _confirmPin.clear();
                _isConfirming = false;
              });
              Get.snackbar(
                'PIN Set!',
                'Your payment PIN has been set successfully',
                backgroundColor: AppColors.success.withValues(alpha: 0.9),
                colorText: Colors.white,
              );
            } else {
              setState(() {
                _confirmPin.clear();
              });
              Get.snackbar(
                'PIN Mismatch',
                'PINs do not match. Please try again.',
                backgroundColor: AppColors.error.withValues(alpha: 0.9),
                colorText: Colors.white,
              );
            }
          });
        }
      }
    }
  }

  void _onPinDelete() {
    HapticFeedback.lightImpact();
    if (_isConfirming && _confirmPin.isNotEmpty) {
      setState(() => _confirmPin.removeLast());
    } else if (!_isConfirming && _pin.isNotEmpty) {
      setState(() => _pin.removeLast());
    }
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toString();
  }
}

// --- Security Status Card -----------------------------------------------------
class _SecurityStatusCard extends StatelessWidget {
  final bool pinEnabled;
  final bool biometricEnabled;
  const _SecurityStatusCard({
    required this.pinEnabled,
    required this.biometricEnabled,
  });

  int get _score {
    int s = 40;
    if (pinEnabled) s += 30;
    if (biometricEnabled) s += 30;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final score = _score;
    final color = score >= 80
        ? AppColors.success
        : score >= 50
            ? AppColors.warning
            : AppColors.error;
    final label = score >= 80
        ? 'Strong'
        : score >= 50
            ? 'Medium'
            : 'Weak';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.security_rounded, color: color, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Security Level: $label',
                      style: TextStyle(
                        color: color,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$score% protection enabled',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$score%',
                style: TextStyle(
                  color: color,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: score / 100,
              minHeight: 8,
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SecurityTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  const _SecurityTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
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
            trailing,
          ],
        ),
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final String name;
  final String model;
  final bool isCurrent;
  const _DeviceTile({
    required this.name,
    required this.model,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.phone_android_rounded,
          color: isCurrent ? AppColors.primary : AppColors.grey,
          size: 20,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: TextStyle(
                  color: isCurrent ? AppColors.white : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                model,
                style: const TextStyle(color: AppColors.grey, fontSize: 11),
              ),
            ],
          ),
        ),
        if (isCurrent)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Current',
              style: TextStyle(
                color: AppColors.success,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          )
        else
          GestureDetector(
            onTap: () => Get.snackbar(
              'Device Removed',
              'Device has been removed from trusted list',
              backgroundColor: AppColors.error.withValues(alpha: 0.9),
              colorText: Colors.white,
            ),
            child: const Text(
              'Remove',
              style: TextStyle(
                color: AppColors.error,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

// --- PIN Setup View -----------------------------------------------------------
class _PinSetupView extends StatelessWidget {
  final List<String> pin;
  final List<String> confirmPin;
  final bool isConfirming;
  final Function(String) onDigit;
  final VoidCallback onDelete;
  final VoidCallback onCancel;

  const _PinSetupView({
    required this.pin,
    required this.confirmPin,
    required this.isConfirming,
    required this.onDigit,
    required this.onDelete,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final currentPin = isConfirming ? confirmPin : pin;
    return Column(
      children: [
        const SizedBox(height: 32),
        Text(
          isConfirming ? 'Confirm PIN' : 'Set Payment PIN',
          style: const TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isConfirming
              ? 'Enter your PIN again to confirm'
              : 'Enter a 6-digit PIN for transactions',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
        const SizedBox(height: 32),
        // PIN dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(6, (i) {
            final filled = i < currentPin.length;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.symmetric(horizontal: 8),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: filled ? AppColors.primary : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: filled ? AppColors.primary : AppColors.border,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 40),
        // Numpad
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            children: [
              for (final row in [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
                ['', '0', 'DEL'],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: row.map((d) {
                      if (d.isEmpty) return const SizedBox(width: 72);
                      return GestureDetector(
                        onTap: () {
                          if (d == 'DEL') {
                            onDelete();
                          } else {
                            onDigit(d);
                          }
                        },
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: d == 'DEL'
                                ? Colors.transparent
                                : AppColors.surface,
                            shape: BoxShape.circle,
                            border: d == 'DEL'
                                ? null
                                : Border.all(color: AppColors.border),
                          ),
                          child: Center(
                            child: d == 'DEL'
                                ? const Icon(
                                    Icons.backspace_rounded,
                                    color: AppColors.grey,
                                    size: 22,
                                  )
                                : Text(
                                    d,
                                    style: const TextStyle(
                                      color: AppColors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: onCancel,
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
          ),
        ),
      ],
    );
  }
}
