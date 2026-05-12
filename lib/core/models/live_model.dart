

enum LiveType { public, private, audioRoom, videoRoom, pkBattle }

enum LiveStatus { waiting, live, ended }

class LiveModel {
  final String id;
  final String hostId;
  final String hostName;
  final String hostAvatar;
  final String title;
  final String coverImage;
  String get thumbnail => coverImage;
  final LiveType type;
  final LiveStatus status;
  final int viewerCount;
  final int likeCount;
  final int totalGifts;
  final String country;
  final double? latitude;
  final double? longitude;
  final String agoraChannel;
  final String? agoraToken;
  final bool isPrivate;
  final String? password;
  final List<String> tags;
  final List<String> coHosts;
  final String? pkOpponentId;
  final String? pkOpponentName;
  final int pkHostScore;
  final int pkOpponentScore;
  final bool pkActive;
  final int maxSeats;
  final List<Map<String, dynamic>> seats;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String? partyThemeId;
  final bool hasFilter;
  final bool hasBeautification;
  final bool isRecording;
  final List<Map<String, dynamic>> pinnedProducts;
  final String? featuredProductId;
  final Map<String, dynamic> settings;

  LiveModel({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.hostAvatar,
    required this.title,
    this.coverImage = '',
    this.type = LiveType.public,
    this.status = LiveStatus.waiting,
    this.viewerCount = 0,
    this.likeCount = 0,
    this.totalGifts = 0,
    this.country = '',
    this.latitude,
    this.longitude,
    required this.agoraChannel,
    this.agoraToken,
    this.isPrivate = false,
    this.password,
    this.tags = const [],
    this.coHosts = const [],
    this.pkOpponentId,
    this.pkOpponentName,
    this.pkHostScore = 0,
    this.pkOpponentScore = 0,
    this.pkActive = false,
    this.maxSeats = 25,
    this.seats = const [],
    required this.startedAt,
    this.endedAt,
    this.partyThemeId,
    this.hasFilter = false,
    this.hasBeautification = false,
    this.isRecording = false,
    this.pinnedProducts = const [],
    this.featuredProductId,
    this.settings = const {},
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

  factory LiveModel.fromMap(Map<String, dynamic> map) {
    return LiveModel(
      id: (map['id'] ?? map['objectId'] ?? '') as String,
      hostId: (map['hostId'] as String?) ?? '',
      hostName: (map['hostName'] as String?) ?? '',
      hostAvatar: (map['hostAvatar'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      coverImage: (map['coverImage'] as String?) ?? (map['thumbnail'] as String?) ?? '',
      type: LiveType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => LiveType.public,
      ),
      status: LiveStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => LiveStatus.waiting,
      ),
      viewerCount: (map['viewerCount'] as int?) ?? 0,
      likeCount: (map['likeCount'] as int?) ?? 0,
      totalGifts: (map['totalGifts'] as int?) ?? 0,
      country: (map['country'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      agoraChannel: (map['agoraChannel'] as String?) ?? '',
      agoraToken: map['agoraToken'] as String?,
      isPrivate: (map['isPrivate'] as bool?) ?? false,
      password: map['password'] as String?,
      tags: List<String>.from(map['tags'] as Iterable? ?? []),
      coHosts: List<String>.from(map['coHosts'] as Iterable? ?? []),
      pkOpponentId: map['pkOpponentId'] as String?,
      pkOpponentName: map['pkOpponentName'] as String?,
      pkHostScore: (map['pkHostScore'] as int?) ?? 0,
      pkOpponentScore: (map['pkOpponentScore'] as int?) ?? 0,
      pkActive: (map['pkActive'] as bool?) ?? false,
      maxSeats: (map['maxSeats'] as int?) ?? 25,
      seats: List<Map<String, dynamic>>.from(map['seats'] as Iterable? ?? []),
      startedAt: _parseDate(map['startedAt']) ?? DateTime.now(),
      endedAt: _parseDate(map['endedAt']),
      partyThemeId: map['partyThemeId'] as String?,
      hasFilter: (map['hasFilter'] as bool?) ?? false,
      hasBeautification: (map['hasBeautification'] as bool?) ?? false,
      isRecording: (map['isRecording'] as bool?) ?? false,
      pinnedProducts: List<Map<String, dynamic>>.from(
          map['pinnedProducts'] as Iterable? ?? []),
      featuredProductId: map['featuredProductId'] as String?,
      settings: Map<String, dynamic>.from(map['settings'] as Map? ?? {}),
    );
  }

  LiveModel copyWith({
    String? id,
    String? hostId,
    String? hostName,
    String? hostAvatar,
    String? title,
    String? coverImage,
    LiveType? type,
    LiveStatus? status,
    int? viewerCount,
    int? likeCount,
    int? totalGifts,
    String? country,
    double? latitude,
    double? longitude,
    String? agoraChannel,
    String? agoraToken,
    bool? isPrivate,
    String? password,
    List<String>? tags,
    List<String>? coHosts,
    String? pkOpponentId,
    String? pkOpponentName,
    int? pkHostScore,
    int? pkOpponentScore,
    bool? pkActive,
    int? maxSeats,
    List<Map<String, dynamic>>? seats,
    DateTime? startedAt,
    DateTime? endedAt,
    String? partyThemeId,
    bool? hasFilter,
    bool? hasBeautification,
    bool? isRecording,
    List<Map<String, dynamic>>? pinnedProducts,
    String? featuredProductId,
    Map<String, dynamic>? settings,
  }) {
    return LiveModel(
      id: id ?? this.id,
      hostId: hostId ?? this.hostId,
      hostName: hostName ?? this.hostName,
      hostAvatar: hostAvatar ?? this.hostAvatar,
      title: title ?? this.title,
      coverImage: coverImage ?? this.coverImage,
      type: type ?? this.type,
      status: status ?? this.status,
      viewerCount: viewerCount ?? this.viewerCount,
      likeCount: likeCount ?? this.likeCount,
      totalGifts: totalGifts ?? this.totalGifts,
      country: country ?? this.country,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      agoraChannel: agoraChannel ?? this.agoraChannel,
      agoraToken: agoraToken ?? this.agoraToken,
      isPrivate: isPrivate ?? this.isPrivate,
      password: password ?? this.password,
      tags: tags ?? this.tags,
      coHosts: coHosts ?? this.coHosts,
      pkOpponentId: pkOpponentId ?? this.pkOpponentId,
      pkOpponentName: pkOpponentName ?? this.pkOpponentName,
      pkHostScore: pkHostScore ?? this.pkHostScore,
      pkOpponentScore: pkOpponentScore ?? this.pkOpponentScore,
      pkActive: pkActive ?? this.pkActive,
      maxSeats: maxSeats ?? this.maxSeats,
      seats: seats ?? this.seats,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      partyThemeId: partyThemeId ?? this.partyThemeId,
      hasFilter: hasFilter ?? this.hasFilter,
      hasBeautification: hasBeautification ?? this.hasBeautification,
      isRecording: isRecording ?? this.isRecording,
      pinnedProducts: pinnedProducts ?? this.pinnedProducts,
      featuredProductId: featuredProductId ?? this.featuredProductId,
      settings: settings ?? this.settings,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'hostId': hostId,
        'hostName': hostName,
        'hostAvatar': hostAvatar,
        'title': title,
        'coverImage': coverImage,
        'type': type.name,
        'status': status.name,
        'viewerCount': viewerCount,
        'likeCount': likeCount,
        'totalGifts': totalGifts,
        'country': country,
        'latitude': latitude,
        'longitude': longitude,
        'agoraChannel': agoraChannel,
        'agoraToken': agoraToken,
        'isPrivate': isPrivate,
        'password': password,
        'tags': tags,
        'coHosts': coHosts,
        'pkOpponentId': pkOpponentId,
        'pkOpponentName': pkOpponentName,
        'pkHostScore': pkHostScore,
        'pkOpponentScore': pkOpponentScore,
        'pkActive': pkActive,
        'maxSeats': maxSeats,
        'seats': seats,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt?.toIso8601String(),
        'partyThemeId': partyThemeId,
        'hasFilter': hasFilter,
        'hasBeautification': hasBeautification,
        'isRecording': isRecording,
        'pinnedProducts': pinnedProducts,
        'featuredProductId': featuredProductId,
        'settings': settings,
      };

}
