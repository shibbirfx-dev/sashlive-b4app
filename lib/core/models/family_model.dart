

/// Represents a Family (clan) in SashLive.
///
/// Families are groups of up to [maxMembers] users who collaborate,
/// chat, and compete together in family events and leaderboards.
/// Weekly contribution points ([weeklyCoins]) determine the family's
/// leaderboard [rank].
class FamilyModel {
  /// Unique Firestore document ID.
  final String id;

  /// Display name of the family.
  final String name;

  /// Short description of the family.
  final String description;

  /// Optional URL for the family's logo/avatar image.
  final String? logoUrl;

  /// UID of the user who owns/leads the family.
  final String ownerId;

  /// List of member UIDs (includes the owner).
  final List<String> memberIds;

  /// Accumulated gift contribution points for the current week.
  final int weeklyCoins;

  /// Current leaderboard rank (0 = unranked).
  final int rank;

  /// Family level, determined by total contribution history.
  final int level;

  /// Maximum number of members allowed (default: 50).
  final int maxMembers;

  /// Whether the family is publicly discoverable and joinable.
  final bool isPublic;

  /// Timestamp when the family was created.
  final DateTime createdAt;

  const FamilyModel({
    required this.id,
    required this.name,
    this.description = '',
    this.logoUrl,
    required this.ownerId,
    required this.memberIds,
    this.weeklyCoins = 0,
    this.rank = 0,
    this.level = 1,
    this.maxMembers = 50,
    this.isPublic = true,
    required this.createdAt,
  });

  // ---------------------------------------------------------------------------
  // Serialisation
  // ---------------------------------------------------------------------------

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['__type'] == 'Date') {
      return DateTime.tryParse(value['iso'] as String);
    }
    return null;
  }

  factory FamilyModel.fromMap(Map<String, dynamic> map) {
    return FamilyModel(
      id: (map['id'] ?? map['objectId'] ?? '') as String,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      logoUrl: map['logoUrl'] as String?,
      ownerId: map['ownerId'] as String? ?? '',
      memberIds: List<String>.from(map['memberIds'] as List? ?? []),
      weeklyCoins: map['weeklyCoins'] as int? ?? 0,
      rank: map['rank'] as int? ?? 0,
      level: map['level'] as int? ?? 1,
      maxMembers: map['maxMembers'] as int? ?? 50,
      isPublic: map['isPublic'] as bool? ?? true,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'logoUrl': logoUrl,
      'ownerId': ownerId,
      'memberIds': memberIds,
      'weeklyCoins': weeklyCoins,
      'rank': rank,
      'level': level,
      'maxMembers': maxMembers,
      'isPublic': isPublic,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ---------------------------------------------------------------------------
  // copyWith
  // ---------------------------------------------------------------------------

  FamilyModel copyWith({
    String? id,
    String? name,
    String? description,
    String? Function()? logoUrl,
    String? ownerId,
    List<String>? memberIds,
    int? weeklyCoins,
    int? rank,
    int? level,
    int? maxMembers,
    bool? isPublic,
    DateTime? createdAt,
  }) {
    return FamilyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      // Use a callable to allow explicitly setting logoUrl to null.
      logoUrl: logoUrl != null ? logoUrl() : this.logoUrl,
      ownerId: ownerId ?? this.ownerId,
      memberIds: memberIds ?? this.memberIds,
      weeklyCoins: weeklyCoins ?? this.weeklyCoins,
      rank: rank ?? this.rank,
      level: level ?? this.level,
      maxMembers: maxMembers ?? this.maxMembers,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'FamilyModel(id: $id, name: $name, ownerId: $ownerId, '
        'members: ${memberIds.length}/$maxMembers, rank: $rank, level: $level, '
        'weeklyCoins: $weeklyCoins, isPublic: $isPublic)';
  }

  // --- Helpers ---
  int get memberCount => memberIds.length;
  bool get isFull => memberIds.length >= maxMembers;
  int get totalCoins => weeklyCoins;
  bool isOwner(String userId) => ownerId == userId;
}
