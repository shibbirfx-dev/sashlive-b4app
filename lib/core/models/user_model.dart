class UserModel {
  final String uid;
  final String username;
  final String displayName;
  final String email;
  final String phone;
  final String avatar;
  final String bio;
  final String gender;
  final DateTime? birthDate;
  final String country;
  final String city;
  final double? latitude;
  final double? longitude;
  final bool isOnline;
  final DateTime? lastSeen;
  final int coins;
  final int diamonds;
  final int level;
  final int exp;
  final int vipLevel;
  final DateTime? vipExpiry;
  final String?
      nobilityRank; // Baron, Viscount, Earl, Marquis, Duke, King, Emperor
  final DateTime? nobilityExpiry;
  final String? familyId;
  final String? entryAnimation;
  final int followers;
  final int following;
  final int totalGiftsReceived;
  final int totalGiftsSent;
  final String? frameId;
  final String? entryAnimationId;
  final String? agencyId;
  final bool isHost;
  final bool isAgent;
  final bool isCoinSeller;
  final bool isVerified;
  final bool isLive;
  final String? currentLiveId;
  final List<String> photos;
  final List<String> interests;
  final String? inviteCode;
  final String? invitedBy;
  final bool locationVisible;
  final bool onlineVisible;
  final DateTime createdAt;
  final String? fcmToken;
  final Map<String, dynamic>? preferences;
  final List<String> badges;

  UserModel({
    required this.uid,
    required this.username,
    required this.displayName,
    this.email = '',
    this.phone = '',
    this.avatar = '',
    this.bio = '',
    this.gender = '',
    this.birthDate,
    this.country = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.isOnline = false,
    this.lastSeen,
    this.coins = 0,
    this.diamonds = 0,
    this.level = 1,
    this.exp = 0,
    this.vipLevel = 0,
    this.vipExpiry,
    this.nobilityRank,
    this.nobilityExpiry,
    this.familyId,
    this.entryAnimation,
    this.followers = 0,
    this.following = 0,
    this.totalGiftsReceived = 0,
    this.totalGiftsSent = 0,
    this.frameId,
    this.entryAnimationId,
    this.agencyId,
    this.isHost = false,
    this.isAgent = false,
    this.isCoinSeller = false,
    this.isVerified = false,
    this.isLive = false,
    this.currentLiveId,
    this.photos = const [],
    this.interests = const [],
    this.inviteCode,
    this.invitedBy,
    this.locationVisible = true,
    this.onlineVisible = true,
    required this.createdAt,
    this.fcmToken,
    this.preferences,
    this.badges = const [],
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

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: (map['uid'] as String?) ?? '',
      username: (map['username'] as String?) ?? '',
      displayName: (map['displayName'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      avatar: (map['avatar'] as String?) ?? '',
      bio: (map['bio'] as String?) ?? '',
      gender: (map['gender'] as String?) ?? '',
      birthDate: _parseDate(map['birthDate']),
      country: (map['country'] as String?) ?? '',
      city: (map['city'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 
                (map['location'] is Map && (map['location'] as Map)['__type'] == 'GeoPoint' 
                  ? ((map['location'] as Map)['latitude'] as num?)?.toDouble() 
                  : null),
      longitude: (map['longitude'] as num?)?.toDouble() ?? 
                 (map['location'] is Map && (map['location'] as Map)['__type'] == 'GeoPoint' 
                  ? ((map['location'] as Map)['longitude'] as num?)?.toDouble() 
                  : null),
      isOnline: (map['isOnline'] as bool?) ?? false,
      lastSeen: _parseDate(map['lastSeen']),
      coins: (map['coins'] as int?) ?? 0,
      diamonds: (map['diamonds'] as int?) ?? 0,
      level: (map['level'] as int?) ?? 1,
      exp: (map['exp'] as int?) ?? 0,
      vipLevel: (map['vipLevel'] as int?) ?? 0,
      vipExpiry: _parseDate(map['vipExpiry']),
      nobilityRank: map['nobilityRank'] as String?,
      nobilityExpiry: _parseDate(map['nobilityExpiry']),
      familyId: map['familyId'] as String?,
      entryAnimation: map['entryAnimation'] as String?,
      followers: (map['followers'] as int?) ?? 0,
      following: (map['following'] as int?) ?? 0,
      totalGiftsReceived: (map['totalGiftsReceived'] as int?) ?? 0,
      totalGiftsSent: (map['totalGiftsSent'] as int?) ?? 0,
      frameId: map['frameId'] as String?,
      entryAnimationId: map['entryAnimationId'] as String?,
      agencyId: map['agencyId'] as String?,
      isHost: (map['isHost'] as bool?) ?? false,
      isAgent: (map['isAgent'] as bool?) ?? false,
      isCoinSeller: (map['isCoinSeller'] as bool?) ?? false,
      isVerified: (map['isVerified'] as bool?) ?? false,
      isLive: (map['isLive'] as bool?) ?? false,
      currentLiveId: map['currentLiveId'] as String?,
      photos: List<String>.from(map['photos'] as Iterable? ?? []),
      interests: List<String>.from(map['interests'] as Iterable? ?? []),
      inviteCode: map['inviteCode'] as String?,
      invitedBy: map['invitedBy'] as String?,
      locationVisible: (map['locationVisible'] as bool?) ?? true,
      onlineVisible: (map['onlineVisible'] as bool?) ?? true,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      fcmToken: map['fcmToken'] as String?,
      preferences: map['preferences'] as Map<String, dynamic>?,
      badges: List<String>.from(map['badges'] as Iterable? ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'displayName': displayName,
      'email': email,
      'phone': phone,
      'avatar': avatar,
      'bio': bio,
      'gender': gender,
      'birthDate': birthDate?.toIso8601String(),
      'country': country,
      'city': city,
      'latitude': latitude,
      'longitude': longitude,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
      'coins': coins,
      'diamonds': diamonds,
      'level': level,
      'exp': exp,
      'vipLevel': vipLevel,
      'vipExpiry': vipExpiry?.toIso8601String(),
      'nobilityRank': nobilityRank,
      'nobilityExpiry': nobilityExpiry?.toIso8601String(),
      'familyId': familyId,
      'entryAnimation': entryAnimation,
      'followers': followers,
      'following': following,
      'totalGiftsReceived': totalGiftsReceived,
      'totalGiftsSent': totalGiftsSent,
      'frameId': frameId,
      'entryAnimationId': entryAnimationId,
      'agencyId': agencyId,
      'isHost': isHost,
      'isAgent': isAgent,
      'isCoinSeller': isCoinSeller,
      'isVerified': isVerified,
      'isLive': isLive,
      'currentLiveId': currentLiveId,
      'photos': photos,
      'interests': interests,
      'inviteCode': inviteCode,
      'invitedBy': invitedBy,
      'locationVisible': locationVisible,
      'onlineVisible': onlineVisible,
      'createdAt': createdAt.toIso8601String(),
      'fcmToken': fcmToken,
      'preferences': preferences,
      'badges': badges,
    };
  }

  UserModel copyWith({
    String? uid,
    String? username,
    String? displayName,
    String? email,
    String? phone,
    String? avatar,
    String? bio,
    String? gender,
    DateTime? birthDate,
    String? country,
    String? city,
    double? latitude,
    double? longitude,
    bool? isOnline,
    DateTime? lastSeen,
    int? coins,
    int? diamonds,
    int? level,
    int? exp,
    int? vipLevel,
    DateTime? vipExpiry,
    String? nobilityRank,
    DateTime? nobilityExpiry,
    String? familyId,
    String? entryAnimation,
    int? followers,
    int? following,
    int? totalGiftsReceived,
    int? totalGiftsSent,
    String? frameId,
    String? entryAnimationId,
    String? agencyId,
    bool? isHost,
    bool? isAgent,
    bool? isCoinSeller,
    bool? isVerified,
    bool? isLive,
    String? currentLiveId,
    List<String>? photos,
    List<String>? interests,
    String? inviteCode,
    String? invitedBy,
    bool? locationVisible,
    bool? onlineVisible,
    DateTime? createdAt,
    String? fcmToken,
    Map<String, dynamic>? preferences,
    List<String>? badges,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      bio: bio ?? this.bio,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      country: country ?? this.country,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      coins: coins ?? this.coins,
      diamonds: diamonds ?? this.diamonds,
      level: level ?? this.level,
      exp: exp ?? this.exp,
      vipLevel: vipLevel ?? this.vipLevel,
      vipExpiry: vipExpiry ?? this.vipExpiry,
      nobilityRank: nobilityRank ?? this.nobilityRank,
      nobilityExpiry: nobilityExpiry ?? this.nobilityExpiry,
      familyId: familyId ?? this.familyId,
      entryAnimation: entryAnimation ?? this.entryAnimation,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      totalGiftsReceived: totalGiftsReceived ?? this.totalGiftsReceived,
      totalGiftsSent: totalGiftsSent ?? this.totalGiftsSent,
      frameId: frameId ?? this.frameId,
      entryAnimationId: entryAnimationId ?? this.entryAnimationId,
      agencyId: agencyId ?? this.agencyId,
      isHost: isHost ?? this.isHost,
      isAgent: isAgent ?? this.isAgent,
      isCoinSeller: isCoinSeller ?? this.isCoinSeller,
      isVerified: isVerified ?? this.isVerified,
      isLive: isLive ?? this.isLive,
      currentLiveId: currentLiveId ?? this.currentLiveId,
      photos: photos ?? this.photos,
      interests: interests ?? this.interests,
      inviteCode: inviteCode ?? this.inviteCode,
      invitedBy: invitedBy ?? this.invitedBy,
      locationVisible: locationVisible ?? this.locationVisible,
      onlineVisible: onlineVisible ?? this.onlineVisible,
      createdAt: createdAt ?? this.createdAt,
      fcmToken: fcmToken ?? this.fcmToken,
      preferences: preferences ?? this.preferences,
      badges: badges ?? this.badges,
    );
  }

  int get age {
    if (birthDate == null) return 0;
    final now = DateTime.now();
    int age = now.year - birthDate!.year;
    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  // --- Parse Compatibility Getters ---
  String get objectId => uid;
  String get photoUrl => avatar;
  String get location => city;
}
