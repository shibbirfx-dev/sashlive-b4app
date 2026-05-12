import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Withdrawal Gateway Service
///
/// SECURITY NOTE: All payment gateway calls that require API keys or private
/// keys are proxied through the backend. The client sends a withdrawal request
/// to the backend endpoint, which holds the credentials securely server-side.
/// No private keys or payment API keys are stored in the client app.
///
/// Handles: USDT (TRC20), EPay, Bank Transfer, PayPal, Payoneer, Binance (BEP20)
class WithdrawalGatewayService extends GetxService {
  final Dio _dio = Dio();

  // Backend withdrawal proxy endpoint — all gateway calls go through here
  static const String _backendBase = String.fromEnvironment(
    'WITHDRAWAL_API_URL',
    defaultValue: 'https://api.sashlive.app/v1/withdrawals',
  );

  @override
  void onInit() {
    super.onInit();
    _dio.options = BaseOptions(
      baseUrl: _backendBase,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    );
  }

  /// ── USDT (TRC20) - Fastest, 15 min processing ─────────────────────
  /// Proxied through backend — private key never leaves the server.
  Future<Map<String, dynamic>> withdrawUsdtTrc20({
    required String tronWalletAddress,
    required double amountUsdt,
    required String userId,
  }) async {
    try {
      debugPrint(
          '[WithdrawalGateway] USDT TRC20: $amountUsdt USDT to $tronWalletAddress',);

      final response = await _dio.post(
        '/usdt-trc20',
        data: {
          'walletAddress': tronWalletAddress,
          'amount': amountUsdt,
          'userId': userId,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'txId': response.data['txId'],
          'gateway': 'USDT_TRC20',
          'processingTime': '15 minutes',
          'amount': amountUsdt,
        };
      }
      return {'success': false, 'error': 'API error: ${response.statusCode}'};
    } catch (e) {
      debugPrint('[WithdrawalGateway] USDT TRC20 error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// ── EPay - Bangladesh users ───────────────────────────────────────────
  Future<Map<String, dynamic>> withdrawEPay({
    required String ePayAccount,
    required double amountUsd,
    required String userId,
  }) async {
    try {
      debugPrint('[WithdrawalGateway] EPay: \$$amountUsd to $ePayAccount');

      final response = await _dio.post(
        '/epay',
        data: {
          'account': ePayAccount,
          'amount': amountUsd,
          'userId': userId,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'transactionId': response.data['transaction_id'],
          'gateway': 'EPAY',
          'processingTime': 'Fast (minutes to hours)',
          'amount': amountUsd,
          'note': 'Exchange USD to bKash/Nagad locally',
        };
      }
      return {
        'success': false,
        'error': 'EPay API error: ${response.statusCode}',
      };
    } catch (e) {
      debugPrint('[WithdrawalGateway] EPay error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// ── Bank Transfer - 3-7 days, higher charges ────────────────────────
  Future<Map<String, dynamic>> withdrawBankTransfer({
    required String bankAccount,
    required String bankCode,
    required double amount,
    required String currency,
  }) async {
    try {
      debugPrint('[WithdrawalGateway] Bank Transfer: $amount $currency');

      final response = await _dio.post(
        '/bank-transfer',
        data: {
          'bankAccount': bankAccount,
          'bankCode': bankCode,
          'amount': amount,
          'currency': currency,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'transactionId': response.data['transactionId'],
          'gateway': 'BANK_TRANSFER',
          'processingTime': '3-7 days',
          'amount': amount,
          'charges': amount * 0.03,
          'note': 'Higher charges may apply',
        };
      }
      return {'success': false, 'error': 'Bank transfer error'};
    } catch (e) {
      debugPrint('[WithdrawalGateway] Bank Transfer error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// ── PayPal (Region Dependent) ─────────────────────────────────────────
  Future<Map<String, dynamic>> withdrawPayPal({
    required String payPalEmail,
    required double amount,
    required String currency,
  }) async {
    try {
      debugPrint(
          '[WithdrawalGateway] PayPal: $amount $currency to $payPalEmail',);

      final response = await _dio.post(
        '/paypal',
        data: {
          'email': payPalEmail,
          'amount': amount,
          'currency': currency,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'batchId': response.data['batchId'],
          'gateway': 'PAYPAL',
          'processingTime': 'Region dependent',
          'amount': amount,
        };
      }
      return {'success': false, 'error': 'PayPal API error'};
    } catch (e) {
      debugPrint('[WithdrawalGateway] PayPal error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// ── Payoneer (Region Dependent) ──────────────────────────────────────
  Future<Map<String, dynamic>> withdrawPayoneer({
    required String payoneerAccount,
    required double amount,
    required String currency,
  }) async {
    try {
      debugPrint('[WithdrawalGateway] Payoneer: $amount $currency');

      final response = await _dio.post(
        '/payoneer',
        data: {
          'account': payoneerAccount,
          'amount': amount,
          'currency': currency,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'transactionId': response.data['transactionId'],
          'gateway': 'PAYONEER',
          'processingTime': 'Region dependent',
          'amount': amount,
        };
      }
      return {'success': false, 'error': 'Payoneer error'};
    } catch (e) {
      debugPrint('[WithdrawalGateway] Payoneer error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  /// ── Binance (BEP20) - Region Dependent ──────────────────────────────
  Future<Map<String, dynamic>> withdrawBinanceBep20({
    required String binanceWalletAddress,
    required double amountUsdt,
    required String network,
  }) async {
    try {
      debugPrint(
          '[WithdrawalGateway] Binance BEP20: $amountUsdt USDT to $binanceWalletAddress',);

      final response = await _dio.post(
        '/binance-bep20',
        data: {
          'walletAddress': binanceWalletAddress,
          'amount': amountUsdt,
          'network': network,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'id': response.data['id'],
          'gateway': 'BINANCE_BEP20',
          'processingTime': 'Region dependent',
          'amount': amountUsdt,
        };
      }
      return {'success': false, 'error': 'Binance API error'};
    } catch (e) {
      debugPrint('[WithdrawalGateway] Binance BEP20 error: $e');
      return {'success': false, 'error': e.toString()};
    }
  }
}
