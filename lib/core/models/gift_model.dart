// Gift category enum
enum GiftCategory {
  basic,
  premium,
  luxury,
  epic,
  legendary;

  /// Parse from a string value (case-insensitive). Defaults to [basic].
  static GiftCategory fromString(String value) {
    switch (value.toLowerCase()) {
      case 'premium':
        return GiftCategory.premium;
      case 'luxury':
        return GiftCategory.luxury;
      case 'epic':
        return GiftCategory.epic;
      case 'legendary':
        return GiftCategory.legendary;
      case 'basic':
      default:
        return GiftCategory.basic;
    }
  }

  /// Serialise to the string stored in Firestore / maps.
  String get value => name; // 'basic', 'premium', etc.
}

// ─── GiftModel ────────────────────────────────────────────────────────────────

/// Represents a virtual gift available in the gift panel.
///
/// Firestore path: gifts/{giftId}  (catalog, read-only)
class GiftModel {
  final String id;
  final String name;
  final String imageUrl;
  final String? svgaUrl;
  final int coins;
  final GiftCategory category;
  final bool isAnimated;
  final bool isFullscreen;
  final int sortOrder;

  const GiftModel({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.svgaUrl,
    required this.coins,
    this.category = GiftCategory.basic,
    this.isAnimated = false,
    this.isFullscreen = false,
    this.sortOrder = 0,
  });

  factory GiftModel.fromMap(Map<String, dynamic> map) => GiftModel(
        id: map['id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        imageUrl: map['imageUrl'] as String? ?? '',
        svgaUrl: map['svgaUrl'] as String?,
        coins: map['coins'] as int? ?? 0,
        category: GiftCategory.fromString(map['category'] as String? ?? ''),
        isAnimated: map['isAnimated'] as bool? ?? false,
        isFullscreen: map['isFullscreen'] as bool? ?? false,
        sortOrder: map['sortOrder'] as int? ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'imageUrl': imageUrl,
        'svgaUrl': svgaUrl,
        'coins': coins,
        'category': category.value,
        'isAnimated': isAnimated,
        'isFullscreen': isFullscreen,
        'sortOrder': sortOrder,
      };

  GiftModel copyWith({
    String? id,
    String? name,
    String? imageUrl,
    String? svgaUrl,
    int? coins,
    GiftCategory? category,
    bool? isAnimated,
    bool? isFullscreen,
    int? sortOrder,
  }) =>
      GiftModel(
        id: id ?? this.id,
        name: name ?? this.name,
        imageUrl: imageUrl ?? this.imageUrl,
        svgaUrl: svgaUrl ?? this.svgaUrl,
        coins: coins ?? this.coins,
        category: category ?? this.category,
        isAnimated: isAnimated ?? this.isAnimated,
        isFullscreen: isFullscreen ?? this.isFullscreen,
        sortOrder: sortOrder ?? this.sortOrder,
      );

  /// Returns an emoji icon representing the gift category.
  String get icon {
    switch (category) {
      case GiftCategory.basic:
        return '🌹';
      case GiftCategory.premium:
        return '💎';
      case GiftCategory.luxury:
        return '🚗';
      case GiftCategory.epic:
        return '🏰';
      case GiftCategory.legendary:
        return '🌌';
    }
  }

  // Default gifts list
  static List<GiftModel> get defaultGifts => const [
        GiftModel(
          id: 'g1',
          name: 'Rose',
          imageUrl: 'assets/icons/gift_rose.png',
          coins: 1,
          category: GiftCategory.basic,
          sortOrder: 1,
        ),
        GiftModel(
          id: 'g2',
          name: 'Heart',
          imageUrl: 'assets/icons/gift_heart.png',
          coins: 5,
          category: GiftCategory.basic,
          sortOrder: 2,
        ),
        GiftModel(
          id: 'g3',
          name: 'Kiss',
          imageUrl: 'assets/icons/gift_kiss.png',
          coins: 10,
          category: GiftCategory.basic,
          sortOrder: 3,
        ),
        GiftModel(
          id: 'g4',
          name: 'Teddy Bear',
          imageUrl: 'assets/icons/gift_teddy.png',
          coins: 50,
          category: GiftCategory.premium,
          sortOrder: 4,
        ),
        GiftModel(
          id: 'g5',
          name: 'Diamond Ring',
          imageUrl: 'assets/icons/gift_ring.png',
          coins: 100,
          category: GiftCategory.premium,
          sortOrder: 5,
        ),
        GiftModel(
          id: 'g6',
          name: 'Sports Car',
          imageUrl: 'assets/icons/gift_car.png',
          coins: 500,
          category: GiftCategory.luxury,
          isAnimated: true,
          svgaUrl: 'assets/svga/car.svga',
          sortOrder: 6,
        ),
        GiftModel(
          id: 'g7',
          name: 'Yacht',
          imageUrl: 'assets/icons/gift_yacht.png',
          coins: 1000,
          category: GiftCategory.luxury,
          isAnimated: true,
          isFullscreen: true,
          svgaUrl: 'assets/svga/yacht.svga',
          sortOrder: 7,
        ),
        GiftModel(
          id: 'g8',
          name: 'Castle',
          imageUrl: 'assets/icons/gift_castle.png',
          coins: 5000,
          category: GiftCategory.epic,
          isAnimated: true,
          isFullscreen: true,
          svgaUrl: 'assets/svga/castle.svga',
          sortOrder: 8,
        ),
        GiftModel(
          id: 'g9',
          name: 'Galaxy',
          imageUrl: 'assets/icons/gift_galaxy.png',
          coins: 10000,
          category: GiftCategory.epic,
          isAnimated: true,
          isFullscreen: true,
          svgaUrl: 'assets/svga/galaxy.svga',
          sortOrder: 9,
        ),
        GiftModel(
          id: 'g10',
          name: 'Universe',
          imageUrl: 'assets/icons/gift_universe.png',
          coins: 50000,
          category: GiftCategory.legendary,
          isAnimated: true,
          isFullscreen: true,
          svgaUrl: 'assets/svga/universe.svga',
          sortOrder: 10,
        ),
      ];
}

// ─── GiftTransaction ──────────────────────────────────────────────────────────

/// Records a single gift-send event.
///
/// Firestore path: gift_transactions/{txId}
class GiftTransaction {
  final String id;
  final String senderId;
  final String receiverId;
  final String giftId;
  final int coins;
  final int diamonds;
  final String? liveId;
  final DateTime timestamp;

  const GiftTransaction({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.giftId,
    required this.coins,
    required this.diamonds,
    this.liveId,
    required this.timestamp,
  });

  factory GiftTransaction.fromMap(Map<String, dynamic> map) => GiftTransaction(
        id: map['id'] as String? ?? '',
        senderId: map['senderId'] as String? ?? '',
        receiverId: map['receiverId'] as String? ?? '',
        giftId: map['giftId'] as String? ?? '',
        coins: map['coins'] as int? ?? 0,
        diamonds: map['diamonds'] as int? ?? 0,
        liveId: map['liveId'] as String?,
        timestamp: map['timestamp'] is DateTime
            ? map['timestamp'] as DateTime
            : DateTime.fromMillisecondsSinceEpoch(
                (map['timestamp'] as int?) ?? 0,
              ),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'senderId': senderId,
        'receiverId': receiverId,
        'giftId': giftId,
        'coins': coins,
        'diamonds': diamonds,
        'liveId': liveId,
        'timestamp': timestamp.millisecondsSinceEpoch,
      };

  GiftTransaction copyWith({
    String? id,
    String? senderId,
    String? receiverId,
    String? giftId,
    int? coins,
    int? diamonds,
    String? liveId,
    DateTime? timestamp,
  }) =>
      GiftTransaction(
        id: id ?? this.id,
        senderId: senderId ?? this.senderId,
        receiverId: receiverId ?? this.receiverId,
        giftId: giftId ?? this.giftId,
        coins: coins ?? this.coins,
        diamonds: diamonds ?? this.diamonds,
        liveId: liveId ?? this.liveId,
        timestamp: timestamp ?? this.timestamp,
      );
}
