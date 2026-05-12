import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sashlive/core/theme/app_colors.dart';

// --- Login Activity Screen ----------------------------------------------------
class LoginActivityScreen extends StatelessWidget {
  const LoginActivityScreen({super.key});

  static final _sessions = [
    _Session(
        device: 'iPhone 15 Pro',
        os: 'iOS 17.2',
        location: 'New York, US',
        ip: '192.168.1.1',
        lastActive: DateTime.now(),
        isCurrent: true,),
    _Session(
        device: 'MacBook Pro',
        os: 'macOS 14.2',
        location: 'New York, US',
        ip: '192.168.1.2',
        lastActive: DateTime.now().subtract(const Duration(hours: 2)),
        isCurrent: false,),
    _Session(
        device: 'Samsung Galaxy S24',
        os: 'Android 14',
        location: 'Los Angeles, US',
        ip: '10.0.0.1',
        lastActive: DateTime.now().subtract(const Duration(days: 1)),
        isCurrent: false,),
    _Session(
        device: 'Chrome Browser',
        os: 'Windows 11',
        location: 'Chicago, US',
        ip: '172.16.0.1',
        lastActive: DateTime.now().subtract(const Duration(days: 3)),
        isCurrent: false,),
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
        title: const Text('?? Login Activity',
            style: TextStyle(
                color: AppColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins',),),
        actions: [
          TextButton(
            onPressed: () => Get.dialog(AlertDialog(
              backgroundColor: AppColors.surface,
              title: const Text('Sign Out All Devices',
                  style: TextStyle(color: AppColors.white),),
              content: const Text(
                  'This will sign you out of all devices except this one.',
                  style: TextStyle(color: AppColors.textSecondary),),
              actions: [
                TextButton(
                    onPressed: () => Get.back(), child: const Text('Cancel'),),
                ElevatedButton(
                  onPressed: () {
                    Get.back();
                    Get.snackbar('? Done', 'Signed out of all other devices',
                        backgroundColor: AppColors.success,
                        colorText: Colors.white,);
                  },
                  style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,),
                  child: const Text('Sign Out All'),
                ),
              ],
            ),),
            child: const Text('Sign Out All',
                style: TextStyle(
                    color: AppColors.error,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,),),
          ),
        ],
      ),
      body: ListView(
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
                      'Review all devices that are currently signed in to your account. Sign out any devices you don\'t recognize.',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                          height: 1.4,),),),
            ],),
          ),
          const SizedBox(height: 14),
          const Text('Active Sessions',
              style: TextStyle(
                  color: AppColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,),),
          const SizedBox(height: 10),
          ..._sessions.map((s) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: s.isCurrent
                      ? AppColors.success.withValues(alpha: 0.06)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: s.isCurrent
                          ? AppColors.success.withValues(alpha: 0.3)
                          : AppColors.border,),
                ),
                child: Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: s.isCurrent
                          ? AppColors.success.withValues(alpha: 0.15)
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_deviceIcon(s.device),
                        color: s.isCurrent ? AppColors.success : AppColors.grey,
                        size: 22,),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Row(children: [
                          Text(s.device,
                              style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,),),
                          if (s.isCurrent) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2,),
                              decoration: BoxDecoration(
                                  color:
                                      AppColors.success.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),),
                              child: const Text('Current',
                                  style: TextStyle(
                                      color: AppColors.success,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,),),
                            ),
                          ],
                        ],),
                        Text('${s.os} · ${s.location}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 11,),),
                        Text('IP: ${s.ip} · ${_timeAgo(s.lastActive)}',
                            style: const TextStyle(
                                color: AppColors.grey, fontSize: 10,),),
                      ],),),
                  if (!s.isCurrent)
                    GestureDetector(
                      onTap: () => Get.snackbar(
                          '? Signed Out', 'Device has been signed out',
                          backgroundColor:
                              AppColors.success.withValues(alpha: 0.9),
                          colorText: Colors.white,),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6,),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.3),),
                        ),
                        child: const Text('Sign Out',
                            style: TextStyle(
                                color: AppColors.error,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,),),
                      ),
                    ),
                ],),
              ),),
        ],
      ),
    );
  }

  IconData _deviceIcon(String device) {
    if (device.contains('iPhone') || device.contains('Samsung')) {
      return Icons.phone_android_rounded;
    }
    if (device.contains('MacBook') || device.contains('Windows')) {
      return Icons.laptop_rounded;
    }
    if (device.contains('Chrome') || device.contains('Browser')) {
      return Icons.web_rounded;
    }
    return Icons.devices_rounded;
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _Session {
  final String device, os, location, ip;
  final DateTime lastActive;
  final bool isCurrent;
  const _Session(
      {required this.device,
      required this.os,
      required this.location,
      required this.ip,
      required this.lastActive,
      required this.isCurrent,});
}

