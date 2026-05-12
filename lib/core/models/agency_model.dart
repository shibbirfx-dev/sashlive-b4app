class AgencyModel {
  final String id;
  final String name;
  final String ownerId;
  final String ownerName;
  final String ownerAvatar;
  final int totalHosts;
  final double totalEarnings;
  final double todayEarnings;
  final String? description;
  final int rank;
  final double commissionRate;
  final String? requirements;
  final DateTime createdAt;
  final bool isVerified;

  AgencyModel({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.ownerName,
    required this.ownerAvatar,
    this.totalHosts = 0,
    this.totalEarnings = 0.0,
    this.todayEarnings = 0.0,
    this.description,
    this.rank = 0,
    this.commissionRate = 0.05,
    this.requirements,
    required this.createdAt,
    this.isVerified = false,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['__type'] == 'Date') {
      return DateTime.tryParse(value['iso'] as String);
    }
    return null;
  }

  factory AgencyModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return AgencyModel(
      id: id ?? map['id'] ?? map['objectId'] ?? '',
      name: map['name'] ?? '',
      ownerId: map['ownerId'] ?? '',
      ownerName: map['ownerName'] ?? '',
      ownerAvatar: map['ownerAvatar'] ?? '',
      totalHosts: map['totalHosts'] ?? 0,
      totalEarnings: (map['totalEarnings'] as num?)?.toDouble() ?? 0.0,
      todayEarnings: (map['todayEarnings'] as num?)?.toDouble() ?? 0.0,
      description: map['description'],
      rank: map['rank'] ?? 0,
      commissionRate: (map['commissionRate'] as num?)?.toDouble() ?? 0.05,
      requirements: map['requirements'],
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      isVerified: map['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'ownerId': ownerId,
      'ownerName': ownerName,
      'ownerAvatar': ownerAvatar,
      'totalHosts': totalHosts,
      'totalEarnings': totalEarnings,
      'todayEarnings': todayEarnings,
      'description': description,
      'rank': rank,
      'commissionRate': commissionRate,
      'requirements': requirements,
      'createdAt': createdAt.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  AgencyModel copyWith({
    String? name,
    int? totalHosts,
    double? totalEarnings,
    double? todayEarnings,
    String? description,
    int? rank,
    double? commissionRate,
    bool? isVerified,
  }) {
    return AgencyModel(
      id: id,
      name: name ?? this.name,
      ownerId: ownerId,
      ownerName: ownerName,
      ownerAvatar: ownerAvatar,
      totalHosts: totalHosts ?? this.totalHosts,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      description: description ?? this.description,
      rank: rank ?? this.rank,
      commissionRate: commissionRate ?? this.commissionRate,
      requirements: requirements,
      createdAt: createdAt,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

class AgencyHostRequestModel {
  final String id;
  final String agencyId;
  final String hostId;
  final String hostName;
  final String hostAvatar;
  final int level;
  final int followers;
  final String status; // pending, accepted, rejected
  final DateTime requestedAt;

  AgencyHostRequestModel({
    required this.id,
    required this.agencyId,
    required this.hostId,
    required this.hostName,
    required this.hostAvatar,
    required this.level,
    required this.followers,
    required this.status,
    required this.requestedAt,
  });

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['__type'] == 'Date') {
      return DateTime.tryParse(value['iso'] as String);
    }
    return null;
  }

  factory AgencyHostRequestModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return AgencyHostRequestModel(
      id: id ?? map['id'] ?? map['objectId'] ?? '',
      agencyId: map['agencyId'] ?? '',
      hostId: map['hostId'] ?? '',
      hostName: map['hostName'] ?? '',
      hostAvatar: map['hostAvatar'] ?? '',
      level: map['level'] ?? 1,
      followers: map['followers'] ?? 0,
      status: map['status'] ?? 'pending',
      requestedAt: _parseDate(map['requestedAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'agencyId': agencyId,
      'hostId': hostId,
      'hostName': hostName,
      'hostAvatar': hostAvatar,
      'level': level,
      'followers': followers,
      'status': status,
      'requestedAt': requestedAt.toIso8601String(),
    };
  }
}
