

/// The type of content in a post.
enum PostType {
  /// A single image or image gallery post.
  image,

  /// A video post.
  video,

  /// A short-form vertical reel.
  reel,

  /// A text-only post.
  text,
}

/// Represents a user post in the social feed.
///
/// Includes all fields required for feed rendering, engagement tracking,
/// and content discovery. [authorName] and [authorAvatar] are denormalized
/// copies of the author's display name and avatar URL so that feed items
/// can be rendered without an additional user lookup.
class PostModel {
  /// Unique Firestore document ID for this post.
  final String id;

  /// UID of the user who created the post.
  final String userId;

  /// Display name of the post author (denormalized for fast rendering).
  final String authorName;

  /// Avatar URL of the post author (denormalized for fast rendering).
  final String authorAvatar;

  /// Text caption accompanying the post.
  final String caption;

  /// Ordered list of media URLs (images or video) attached to the post.
  /// Up to 9 items for image posts; single item for video/reel posts.
  final List<String> mediaUrls;

  /// The content type of this post.
  final PostType type;

  /// Optional thumbnail URL used for video and reel posts.
  final String? thumbnailUrl;

  /// Total number of likes this post has received.
  final int likes;

  /// Total number of comments on this post.
  final int comments;

  /// Total number of shares.
  final int shares;

  /// Total number of gifts sent on this post.
  final int gifts;

  /// List of user IDs who have liked this post.
  final List<String> likedBy;

  /// Hashtag strings associated with this post (without the # prefix).
  final List<String> tags;

  /// List of user IDs mentioned in the caption.
  final List<String> mentions;

  /// Optional human-readable location label.
  final String? location;

  /// Optional latitude for geo-tagged posts.
  final double? latitude;

  /// Optional longitude for geo-tagged posts.
  final double? longitude;

  /// Whether this post is visible to all users ([true]) or only followers ([false]).
  final bool isPublic;

  /// Timestamp when the post was created.
  final DateTime createdAt;

  /// Number of times this post has been viewed.
  final int viewCount;

  /// Optional ID of the background music track.
  final String? musicId;

  /// Optional display name of the background music track.
  final String? musicName;

  // ─── Convenience aliases ────────────────────────────────────────────────────

  /// Alias for [authorName] — the author's display name.
  String get userName => authorName;

  /// Alias for [authorAvatar] — the author's avatar URL.
  String get userAvatar => authorAvatar;

  // ─── Constructor ────────────────────────────────────────────────────────────

  const PostModel({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorAvatar,
    this.caption = '',
    this.mediaUrls = const [],
    this.type = PostType.image,
    this.thumbnailUrl,
    this.likes = 0,
    this.comments = 0,
    this.shares = 0,
    this.gifts = 0,
    this.likedBy = const [],
    this.tags = const [],
    this.mentions = const [],
    this.location,
    this.latitude,
    this.longitude,
    this.isPublic = true,
    required this.createdAt,
    this.viewCount = 0,
    this.musicId,
    this.musicName,
  });

  // ─── Deserialization ────────────────────────────────────────────────────────

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['__type'] == 'Date') {
      return DateTime.tryParse(value['iso'] as String);
    }
    return null;
  }

  /// Creates a [PostModel] from a map.
  factory PostModel.fromMap(Map<String, dynamic> map) => PostModel(
        id: (map['id'] ?? map['objectId'] ?? '') as String,
        userId: map['userId'] as String? ?? '',
        authorName: (map['authorName'] ?? map['userName'] ?? '') as String,
        authorAvatar:
            (map['authorAvatar'] ?? map['userAvatar'] ?? '') as String,
        caption: map['caption'] as String? ?? '',
        mediaUrls: List<String>.from(map['mediaUrls'] as List? ?? []),
        type: PostType.values.firstWhere(
          (e) => e.name == map['type'],
          orElse: () => PostType.image,
        ),
        thumbnailUrl: map['thumbnailUrl'] as String?,
        likes: map['likes'] as int? ?? 0,
        comments: map['comments'] as int? ?? 0,
        shares: map['shares'] as int? ?? 0,
        gifts: map['gifts'] as int? ?? 0,
        likedBy: List<String>.from(map['likedBy'] as List? ?? []),
        tags: List<String>.from(map['tags'] as List? ?? []),
        mentions: List<String>.from(map['mentions'] as List? ?? []),
        location: map['location'] as String?,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        isPublic: map['isPublic'] as bool? ?? true,
        createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
        viewCount: map['viewCount'] as int? ?? 0,
        musicId: map['musicId'] as String?,
        musicName: map['musicName'] as String?,
      );

  // ─── Serialization ──────────────────────────────────────────────────────────

  /// Converts this [PostModel] to a map.
  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'authorName': authorName,
        'authorAvatar': authorAvatar,
        'userName': authorName,
        'userAvatar': authorAvatar,
        'caption': caption,
        'mediaUrls': mediaUrls,
        'type': type.name,
        'thumbnailUrl': thumbnailUrl,
        'likes': likes,
        'comments': comments,
        'shares': shares,
        'gifts': gifts,
        'likedBy': likedBy,
        'tags': tags,
        'mentions': mentions,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'isPublic': isPublic,
        'createdAt': createdAt.toIso8601String(),
        'viewCount': viewCount,
        'musicId': musicId,
        'musicName': musicName,
      };

  // ─── copyWith ───────────────────────────────────────────────────────────────

  /// Returns a copy of this [PostModel] with the given fields replaced.
  PostModel copyWith({
    String? id,
    String? userId,
    String? authorName,
    String? authorAvatar,
    String? caption,
    List<String>? mediaUrls,
    PostType? type,
    String? thumbnailUrl,
    int? likes,
    int? comments,
    int? shares,
    int? gifts,
    List<String>? likedBy,
    List<String>? tags,
    List<String>? mentions,
    String? location,
    double? latitude,
    double? longitude,
    bool? isPublic,
    DateTime? createdAt,
    int? viewCount,
    String? musicId,
    String? musicName,
  }) =>
      PostModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        authorName: authorName ?? this.authorName,
        authorAvatar: authorAvatar ?? this.authorAvatar,
        caption: caption ?? this.caption,
        mediaUrls: mediaUrls ?? this.mediaUrls,
        type: type ?? this.type,
        thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        shares: shares ?? this.shares,
        gifts: gifts ?? this.gifts,
        likedBy: likedBy ?? this.likedBy,
        tags: tags ?? this.tags,
        mentions: mentions ?? this.mentions,
        location: location ?? this.location,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        isPublic: isPublic ?? this.isPublic,
        createdAt: createdAt ?? this.createdAt,
        viewCount: viewCount ?? this.viewCount,
        musicId: musicId ?? this.musicId,
        musicName: musicName ?? this.musicName,
      );

  @override
  String toString() =>
      'PostModel(id: $id, userId: $userId, type: ${type.name}, '
      'caption: $caption, likes: $likes, comments: $comments, '
      'isPublic: $isPublic, createdAt: $createdAt)';
}
