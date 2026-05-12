// ─────────────────────────────────────────────────────────────────────────────
// SashLive — App-wide string constants
// ─────────────────────────────────────────────────────────────────────────────
// All user-facing currency labels live here so a single change propagates
// everywhere. Data field names (coins, diamonds, etc.) remain unchanged.
// ─────────────────────────────────────────────────────────────────────────────

class AppStrings {
  AppStrings._();

  // ── Currency ──────────────────────────────────────────────────────────────
  /// Singular display name for the in-app coin currency.
  static const String sashCoin = 'SashCoin';

  /// Plural display name for the in-app coin currency.
  static const String sashCoins = 'SashCoins';

  /// Short abbreviation shown in tight spaces (e.g. "5K SC").
  static const String sashCoinShort = 'SC';

  /// Diamond currency display name (unchanged).
  static const String diamond = 'Diamond';
  static const String diamonds = 'Diamonds';

  // ── App Identity ──────────────────────────────────────────────────────────
  static const String appName = 'SashLive';
  static const String tagline = 'Go Live. Connect. Earn.';

  // ── Common Actions ────────────────────────────────────────────────────────
  static const String buyCoins = 'Buy SashCoins';
  static const String topUp = 'Top Up';
  static const String recharge = 'Recharge';
  static const String withdraw = 'Withdraw';
  static const String send = 'Send';
  static const String receive = 'Receive';
  static const String exchange = 'Exchange';

  // ── Wallet Labels ─────────────────────────────────────────────────────────
  static const String myBalance = 'My Balance';
  static const String coinBalance = 'SashCoin Balance';
  static const String earnFreeCoins = 'Earn Free SashCoins';
  static const String coinPackages = 'SashCoin Packages';
  static const String coinHistory = 'SashCoin History';
  static const String coinExchange = 'SashCoin Exchange';
  static const String coinSeller = 'SashCoin Seller';
  static const String coinTrading = 'SashCoin Trading';
  static const String p2pTrading = 'P2P SashCoin Trading';

  // ── Gift Labels ───────────────────────────────────────────────────────────
  static const String sendGift = 'Send Gift';
  static const String giftHistory = 'Gift History';
  static const String giftCatalog = 'Gift Catalog';
  static const String giftRanking = 'Gift Ranking';
  static const String giftStreak = 'Gift Streak';
  static const String giftAnalytics = 'Gift Analytics';

  // ── Conversion rate ───────────────────────────────────────────────────────
  /// Display string for the conversion rate shown in earnings screens.
  static const String conversionRate = '10,000 SashCoins = \$1.00 USD';
  static const String hostPayout = '70% payout to host';

  // ── Snackbar / Toast messages ─────────────────────────────────────────────
  static const String insufficientCoins = 'Not enough SashCoins';
  static const String coinsPurchased = 'SashCoins purchased successfully!';
  static const String coinsAdded = 'SashCoins added to your wallet';
  static const String coinsDeducted = 'SashCoins deducted';
  static const String withdrawalRequested = 'Withdrawal request submitted';
}
