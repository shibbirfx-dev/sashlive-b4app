import 'package:parse_server_sdk_flutter/parse_server_sdk_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../mock/mock_service.dart';

/// Commission split logic for gift revenue
/// Platform: 30%, Agency: 20%, Host: 50% (configurable)
class CommissionService extends GetxService {
  static const double platformFeePercent = 0.30;
  static const double agencyFeePercent = 0.20;
  static const double hostEarningPercent = 0.50;


  /// Process gift revenue with commission split
  ///
  /// Split rules:
  ///   - Platform always takes [platformFeePercent] (30 %).
  ///   - When an agency is present: agency takes [agencyFeePercent] (20 %),
  ///     host takes the remaining [hostEarningPercent] (50 %).
  ///   - When there is NO agency: the agency share is redistributed to the
  ///     host, so host takes 70 % (platform still takes 30 %).
  Future<void> processGiftRevenue({
    required String hostId,
    String? agencyId,
    required double giftValue,
    required String giftId,
    String? liveId,
  }) async {
    try {
      if (MockService.enabled) return;

      // Calculate splits
      final platformRevenue = giftValue * platformFeePercent;
      final agencyRevenue =
          agencyId != null ? giftValue * agencyFeePercent : 0.0;
      final hostEarnings = giftValue - platformRevenue - agencyRevenue;

      // Record revenue transaction
      final revenueDoc = ParseObject('Revenue')
        ..set('hostId', hostId)
        ..set('giftId', giftId)
        ..set('giftValue', giftValue)
        ..set('platformFee', platformRevenue)
        ..set('agencyFee', agencyRevenue)
        ..set('hostEarnings', hostEarnings)
        ..set('platformPercent', platformFeePercent)
        ..set('agencyPercent', agencyFeePercent)
        ..set('hostPercent', hostEarningPercent);
        
      if (agencyId != null) {
        revenueDoc.set('agencyId', agencyId);
      }
      if (liveId != null) {
        revenueDoc.set('liveId', liveId);
      }

      await revenueDoc.save();

      // Update host wallet balance
      final hostDoc = ParseObject('User')..objectId = hostId;
      hostDoc.setIncrement('diamonds', hostEarnings.toInt());
      hostDoc.setIncrement('totalGiftsReceived', giftValue.toInt());
      await hostDoc.save();

      // Update agency wallet if applicable
      if (agencyId != null) {
        final agencyDoc = ParseObject('Agency')..objectId = agencyId;
        agencyDoc.setIncrement('walletBalance', agencyRevenue);
        agencyDoc.setIncrement('totalEarnings', agencyRevenue);
        await agencyDoc.save();
      }
      debugPrint(
          '[CommissionService] Processed gift: $giftValue -> Host: $hostEarnings, Agency: $agencyRevenue, Platform: $platformRevenue',);
    } catch (e) {
      debugPrint('[CommissionService] Error processing revenue: $e');
    }
  }

  /// Process withdrawal with fee calculation.
  ///
  /// This is a pure calculation — no async I/O needed.
  Map<String, dynamic> calculateWithdrawalFee({
    required WithdrawalGateway gateway,
    required double amount,
  }) {
    double feePercent;
    switch (gateway) {
      case WithdrawalGateway.usdtTrc20:
        feePercent = 0.0; // No fee for USDT TRC20
      case WithdrawalGateway.ePay:
        feePercent = 0.02; // 2% fee for EPay
      case WithdrawalGateway.bankTransfer:
        feePercent = 0.03; // 3% fee for bank transfer
      case WithdrawalGateway.payPal:
        feePercent = 0.04; // 4% fee for PayPal
      case WithdrawalGateway.payoneer:
        feePercent = 0.03; // 3% fee for Payoneer
      case WithdrawalGateway.binanceBep20:
        feePercent = 0.01; // 1% fee for Binance BEP20
    }

    final fee = amount * feePercent;
    final netAmount = amount - fee;

    return {
      'grossAmount': amount,
      'fee': fee,
      'netAmount': netAmount,
      'feePercent': feePercent,
    };
  }
}

/// Withdrawal gateway enum (your specified gateways)
enum WithdrawalGateway {
  usdtTrc20, // USDT (TRC20) - TRON blockchain, 15 min processing
  ePay, // EPay - Bangladesh users, exchange to bKash/Nagad
  bankTransfer, // Bank Transfer - 3-7 days, higher charges
  payPal, // PayPal - region-dependent
  payoneer, // Payoneer - region-dependent
  binanceBep20, // Binance (BEP20) - region-dependent
}
