import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';

import 'package:sashlive/core/mock/mock_service.dart';
import 'package:sashlive/core/services/parse_repository.dart';
import '../../auth/controllers/auth_controller.dart';

class EarningsController extends GetxController {
  ParseRepository get _parseRepo => ParseRepository.to;
  // Points system (10,000 points = $1 USD)
  final RxDouble totalPoints = 0.0.obs;
  final RxDouble availablePoints = 0.0.obs;
  final RxDouble pendingPoints = 0.0.obs;

  // USD conversions
  final RxDouble totalEarningsUSD = 0.0.obs;
  final RxDouble todayEarnings = 0.0.obs;
  final RxDouble weekEarnings = 0.0.obs;
  final RxDouble monthEarnings = 0.0.obs;

  // Stats
  final RxInt totalGiftsReceived = 0.obs;
  final RxInt totalLiveHours = 0.obs;
  final RxInt followerCount = 0.obs;
  final RxDouble avgPerStream = 0.0.obs;
  final RxString topSupporter = 'None'.obs;

  // Chart
  final RxString chartPeriod = 'week'.obs;
  final RxList<FlSpot> chartData = <FlSpot>[].obs;
  final RxList<FlSpot> viewerData = <FlSpot>[].obs;
  final RxList<FlSpot> growthData = <FlSpot>[].obs;

  // Missions & History
  final RxList<Map<String, dynamic>> activeMissions = <Map<String, dynamic>>[].obs;
  final RxList<EarningRecord> earningHistory = <EarningRecord>[].obs;

  // Enrollment Status
  final RxBool isCreatorFundEnrolled = false.obs;

  bool get _isMock => MockService.enabled;

  @override
  void onInit() {
    super.onInit();
    ever(Get.find<AuthController>().currentUser, (user) {
      if (user != null) loadEarnings();
    });
    if (Get.find<AuthController>().currentUser.value != null) {
      loadEarnings();
    }
  }

  Future<void> loadEarnings() async {
    try {
      if (_isMock) {
        _loadMockEarnings();
        return;
      }
      await _loadFromParse();
    } catch (e) {
      Get.log('EarningsController error: $e');
      _loadMockEarnings();
    }
  }

  void _loadMockEarnings() {
    totalPoints.value = 284500;
    availablePoints.value = 184500;
    pendingPoints.value = 100000;
    totalEarningsUSD.value = totalPoints.value / 10000;
    todayEarnings.value = 1.24;
    weekEarnings.value = 8.90;
    monthEarnings.value = 28.45;
    totalGiftsReceived.value = 1240;
    totalLiveHours.value = 128;
    followerCount.value = 12400;
    avgPerStream.value = 0.22;
    topSupporter.value = 'Luna Star 💫';
    isCreatorFundEnrolled.value = true;
    
    chartData.value = [
      const FlSpot(0, 0.8), const FlSpot(1, 1.2), const FlSpot(2, 0.6),
      const FlSpot(3, 1.8), const FlSpot(4, 1.1), const FlSpot(5, 2.4),
      const FlSpot(6, 1.24),
    ];
    
    viewerData.value = [
      const FlSpot(0, 1200), const FlSpot(1, 1500), const FlSpot(2, 1100),
      const FlSpot(3, 2400), const FlSpot(4, 1800), const FlSpot(5, 3200),
      const FlSpot(6, 2340),
    ];
    
    growthData.value = [
      const FlSpot(0, 50), const FlSpot(1, 80), const FlSpot(2, 45),
      const FlSpot(3, 120), const FlSpot(4, 90), const FlSpot(5, 150),
      const FlSpot(6, 110),
    ];

    activeMissions.value = [
      {'title': 'Stream 2 hours', 'progress': 45, 'target': 120, 'reward': 20000},
      {'title': 'Receive 10 gifts', 'progress': 7, 'target': 10, 'reward': 5000},
      {'title': 'Gain 5 followers', 'progress': 5, 'target': 5, 'reward': 3000},
    ];

    earningHistory.value = [
      EarningRecord('Gift Revenue', 'From live stream gifts', 78.40, 'stream', DateTime.now().subtract(const Duration(days: 1))),
      EarningRecord('Creator Fund', 'Monthly creator bonus', 23.90, 'fund', DateTime.now().subtract(const Duration(days: 2))),
      EarningRecord('Referral Bonus', 'Friend joined via invite', 10.00, 'referral', DateTime.now().subtract(const Duration(days: 3))),
      EarningRecord('Gift Revenue', 'PK battle gifts', 45.60, 'stream', DateTime.now().subtract(const Duration(days: 5))),
    ];
  }

  Future<void> _loadFromParse() async {
    final user = Get.find<AuthController>().currentUser.value;
    if (user == null) return;

    try {
      final docs = await _parseRepo.getCollection(
        'user_financials',
        filters: {'userId': user.uid, 'type': 'earnings'},
        limit: 1,
      );

      if (docs.isNotEmpty) {
        final data = docs.first;
        totalPoints.value = (data['totalPoints'] as num?)?.toDouble() ?? 0.0;
        availablePoints.value = (data['availablePoints'] as num?)?.toDouble() ?? 0.0;
        pendingPoints.value = (data['pendingPoints'] as num?)?.toDouble() ?? 0.0;
        totalEarningsUSD.value = totalPoints.value / 10000;
        todayEarnings.value = (data['todayEarningsUSD'] as num?)?.toDouble() ?? 0.0;
        weekEarnings.value = (data['weekEarningsUSD'] as num?)?.toDouble() ?? 0.0;
        monthEarnings.value = (data['monthEarningsUSD'] as num?)?.toDouble() ?? 0.0;
        totalGiftsReceived.value = data['totalGiftsReceived'] ?? 0;
        totalLiveHours.value = data['totalLiveHours'] ?? 0;
        followerCount.value = data['followerCount'] ?? 0;
        avgPerStream.value = (data['avgPerStreamUSD'] as num?)?.toDouble() ?? 0.0;
        topSupporter.value = data['topSupporterName'] ?? 'None';
        isCreatorFundEnrolled.value = data['isCreatorFundEnrolled'] ?? false;

        if (data['history'] != null) {
          final List<dynamic> history = data['history'];
          chartData.value = history.asMap().entries.map((e) => FlSpot(e.key.toDouble(), (e.value as num).toDouble())).toList();
        }
      } else {
        _loadMockEarnings();
      }
    } catch (e) {
      Get.log('[EarningsController] Parse load error: $e');
      _loadMockEarnings();
    }
  }

  String getChartLabel(int index) {
    if (chartPeriod.value == 'week') {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return index < days.length ? days[index] : '';
    } else if (chartPeriod.value == 'month') {
      return 'D${index + 1}';
    } else {
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return index < months.length ? months[index] : '';
    }
  }

  Future<void> enrollInCreatorFund() async {
    isCreatorFundEnrolled.value = true;
    if (!_isMock) {
      final user = Get.find<AuthController>().currentUser.value;
      if (user != null) {
        final docs = await _parseRepo.getCollection(
          'user_financials',
          filters: {'userId': user.uid, 'type': 'earnings'},
          limit: 1,
        );
        if (docs.isNotEmpty) {
          await _parseRepo.update('user_financials', docs.first['objectId'], {
            'isCreatorFundEnrolled': true,
          });
        } else {
          await _parseRepo.create('user_financials', {
            'userId': user.uid,
            'type': 'earnings',
            'isCreatorFundEnrolled': true,
          });
        }
      }
    }
  }
}

class EarningRecord {
  final String title;
  final String subtitle;
  final String type;
  final double amount;
  final DateTime createdAt;
  const EarningRecord(this.title, this.subtitle, this.amount, this.type, this.createdAt);
}
