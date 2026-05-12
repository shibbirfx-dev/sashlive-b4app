/// VIP tier model representing a VIP subscription level (1–10).
///
/// Each level defines the coins required to reach it, the monthly subscription
/// price, the privileges unlocked, and optional cosmetic asset URLs.
class VipModel {
  /// VIP level (0 = no VIP, 1–10 = active tiers).
  final int level;

  /// Human-readable tier name, e.g. "VIP 1", "VIP 5".
  final String name;

  /// Cumulative coins required to reach this level.
  final int requiredCoins;

  /// Monthly subscription price in coins.
  final int monthlyPrice;

  /// List of privilege descriptions unlocked at this level.
  final List<String> privileges;

  /// Hex colour string representing this tier (e.g. "#C0C0C0").
  final String color;

  /// URL for the VIP badge asset; null if not yet assigned.
  final String? badgeUrl;

  /// URL for the avatar frame asset; null if not yet assigned.
  final String? frameUrl;

  /// URL for the entry animation asset; null if not yet assigned.
  final String? entryAnimationUrl;

  /// Whether this VIP level is currently active / purchasable.
  final bool isActive;

  const VipModel({
    required this.level,
    required this.name,
    required this.requiredCoins,
    required this.monthlyPrice,
    required this.privileges,
    required this.color,
    this.badgeUrl,
    this.frameUrl,
    this.entryAnimationUrl,
    this.isActive = true,
  });

  // ---------------------------------------------------------------------------
  // Serialisation
  // ---------------------------------------------------------------------------

  factory VipModel.fromMap(Map<String, dynamic> map) {
    return VipModel(
      level: (map['level'] as num?)?.toInt() ?? 0,
      name: map['name'] as String? ?? '',
      requiredCoins: (map['requiredCoins'] as num?)?.toInt() ?? 0,
      monthlyPrice: (map['monthlyPrice'] as num?)?.toInt() ?? 0,
      privileges: List<String>.from(map['privileges'] as List? ?? []),
      color: map['color'] as String? ?? '#FFFFFF',
      badgeUrl: map['badgeUrl'] as String?,
      frameUrl: map['frameUrl'] as String?,
      entryAnimationUrl: map['entryAnimationUrl'] as String?,
      isActive: map['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'level': level,
      'name': name,
      'requiredCoins': requiredCoins,
      'monthlyPrice': monthlyPrice,
      'privileges': privileges,
      'color': color,
      'badgeUrl': badgeUrl,
      'frameUrl': frameUrl,
      'entryAnimationUrl': entryAnimationUrl,
      'isActive': isActive,
    };
  }

  // ---------------------------------------------------------------------------
  // copyWith
  // ---------------------------------------------------------------------------

  VipModel copyWith({
    int? level,
    String? name,
    int? requiredCoins,
    int? monthlyPrice,
    List<String>? privileges,
    String? color,
    String? badgeUrl,
    String? frameUrl,
    String? entryAnimationUrl,
    bool? isActive,
  }) {
    return VipModel(
      level: level ?? this.level,
      name: name ?? this.name,
      requiredCoins: requiredCoins ?? this.requiredCoins,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      privileges: privileges ?? this.privileges,
      color: color ?? this.color,
      badgeUrl: badgeUrl ?? this.badgeUrl,
      frameUrl: frameUrl ?? this.frameUrl,
      entryAnimationUrl: entryAnimationUrl ?? this.entryAnimationUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  // ---------------------------------------------------------------------------
  // Default levels
  // ---------------------------------------------------------------------------

  /// Returns the 10 default VIP tiers with realistic data.
  ///
  /// Levels 1–4 are entry tiers, 5–7 are mid tiers, and 8–10 are elite tiers.
  /// Monthly prices and required coins scale progressively.
  static List<VipModel> get defaultLevels => [
        const VipModel(
          level: 1,
          name: 'VIP 1',
          requiredCoins: 5000,
          monthlyPrice: 500,
          color: '#A8D8A8', // soft green
          privileges: [
            'VIP badge displayed on profile',
            'Priority customer support',
            'Exclusive VIP chat sticker pack',
          ],
        ),
        const VipModel(
          level: 2,
          name: 'VIP 2',
          requiredCoins: 15000,
          monthlyPrice: 1200,
          color: '#89CFF0', // baby blue
          privileges: [
            'All VIP 1 privileges',
            'Custom avatar frame (VIP 2)',
            'Special chat name colour',
            '5% gift coin discount',
          ],
        ),
        const VipModel(
          level: 3,
          name: 'VIP 3',
          requiredCoins: 35000,
          monthlyPrice: 2500,
          color: '#C0C0C0', // silver
          privileges: [
            'All VIP 2 privileges',
            'Silver avatar frame',
            'Entry animation on room join',
            '10% gift coin discount',
            'Hide online status',
          ],
        ),
        const VipModel(
          level: 4,
          name: 'VIP 4',
          requiredCoins: 80000,
          monthlyPrice: 5000,
          color: '#FFD700', // gold
          privileges: [
            'All VIP 3 privileges',
            'Gold avatar frame',
            'Premium entry animation',
            '15% gift coin discount',
            'VIP-only live rooms access',
          ],
        ),
        const VipModel(
          level: 5,
          name: 'VIP 5',
          requiredCoins: 200000,
          monthlyPrice: 10000,
          color: '#E5C100', // deep gold
          privileges: [
            'All VIP 4 privileges',
            'Special VIP badge (level 5+)',
            'Exclusive gift animations',
            '20% gift coin discount',
            'Ad-free experience',
            'Monthly coin bonus (500 coins)',
          ],
        ),
        const VipModel(
          level: 6,
          name: 'VIP 6',
          requiredCoins: 500000,
          monthlyPrice: 20000,
          color: '#B9F2FF', // diamond blue
          privileges: [
            'All VIP 5 privileges',
            'Diamond avatar frame',
            'Animated entry effect',
            '25% gift coin discount',
            'Priority live stream queue',
            'Monthly coin bonus (1200 coins)',
          ],
        ),
        const VipModel(
          level: 7,
          name: 'VIP 7',
          requiredCoins: 1000000,
          monthlyPrice: 40000,
          color: '#9B59B6', // amethyst purple
          privileges: [
            'All VIP 6 privileges',
            'Purple avatar frame',
            'Exclusive purple entry animation',
            '30% gift coin discount',
            'Custom chat bubble',
            'Monthly coin bonus (2500 coins)',
          ],
        ),
        const VipModel(
          level: 8,
          name: 'VIP 8',
          requiredCoins: 2500000,
          monthlyPrice: 80000,
          color: '#E74C3C', // ruby red
          privileges: [
            'All VIP 7 privileges',
            'Ruby avatar frame',
            'Full-screen entry animation',
            '40% gift coin discount',
            'Dedicated personal manager',
            'Monthly coin bonus (5000 coins)',
          ],
        ),
        const VipModel(
          level: 9,
          name: 'VIP 9',
          requiredCoins: 6000000,
          monthlyPrice: 150000,
          color: '#1ABC9C', // emerald
          privileges: [
            'All VIP 8 privileges',
            'Emerald avatar frame',
            'Exclusive emerald entry animation',
            '50% gift coin discount',
            'Early access to new features',
            'Monthly coin bonus (10000 coins)',
          ],
        ),
        const VipModel(
          level: 10,
          name: 'VIP 10',
          requiredCoins: 15000000,
          monthlyPrice: 300000,
          color: '#F39C12', // legendary amber
          privileges: [
            'All VIP 9 privileges',
            'Legendary golden avatar frame',
            'Legendary full-screen entry animation',
            '60% gift coin discount',
            'Exclusive VIP 10 badge',
            'Unlimited monthly coin bonus (20000 coins)',
            'Invitation to exclusive VIP events',
          ],
        ),
      ];

  // ---------------------------------------------------------------------------
  // Legacy helper — kept for backward compatibility
  // ---------------------------------------------------------------------------

  /// Returns the default VIP levels as a [List].
  ///
  /// Prefer the [defaultLevels] getter. This method is retained for code that
  /// already calls [getDefaultLevels].
  static List<VipModel> getDefaultLevels() => defaultLevels;
}
