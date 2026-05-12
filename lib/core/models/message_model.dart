

/// The type of content carried by a [MessageModel].
enum MessageType {
  text,
  image,
  voice,
  gift,
  sticker,
  video;

  /// Parse from a string value (case-insensitive). Defaults to [text].
  static MessageType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'image':
        return MessageType.image;
      case 'voice':
        return MessageType.voice;
      case 'gift':
        return MessageType.gift;
      case 'sticker':
        return MessageType.sticker;
      case 'video':
        return MessageType.video;
      case 'text':
      default:
        return MessageType.text;
    }
  }
}

/// The delivery/read status of a [MessageModel].
enum MessageStatus {
  sending,
  sent,
  delivered,
  seen;

  /// Parse from a string value (case-insensitive). Defaults to [sent].
  static MessageStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'sending':
        return MessageStatus.sending;
      case 'delivered':
        return MessageStatus.delivered;
      case 'seen':
        return MessageStatus.seen;
      case 'sent':
      default:
        return MessageStatus.sent;
    }
  }
}

// ─── MessageModel ─────────────────────────────────────────────────────────────

/// Represents a single message in a direct-message conversation.
///
/// Firestore path: chats/{chatId}/messages/{messageId}
///
/// For gift messages, [giftId] holds a reference to the gift catalog entry
/// (gifts/{giftId}) rather than embedding the full gift data, keeping the
/// document lightweight.
class MessageModel {
  final String id;
  final String chatId;
  final String senderId;

  /// Display name of the sender — denormalised for fast rendering.
  final String senderName;

  /// Avatar URL of the sender — denormalised for fast rendering.
  final String senderAvatar;

  /// Text body of the message. Empty string for non-text types.
  final String content;

  final MessageType type;
  final MessageStatus status;

  /// URL of the attached media (image, voice clip, video, sticker asset).
  /// Null for plain text and gift messages.
  final String? mediaUrl;

  /// Duration in seconds for voice messages; null for all other types.
  final int? duration;

  /// Gift catalog ID for [MessageType.gift] messages.
  /// Null for all other message types.
  final String? giftId;

  /// Whether the message has been soft-deleted by the sender.
  final bool isDeleted;

  final DateTime createdAt;

  /// ID of the message being replied to, if any.
  final String? replyToId;

  /// Snapshot of the replied-to message content for preview rendering.
  final String? replyToContent;

  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.senderName = '',
    this.senderAvatar = '',
    this.content = '',
    this.type = MessageType.text,
    this.status = MessageStatus.sending,
    this.mediaUrl,
    this.duration,
    this.giftId,
    this.isDeleted = false,
    required this.createdAt,
    this.replyToId,
    this.replyToContent,
  });

  // ─── Serialisation ──────────────────────────────────────────────────────────

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['__type'] == 'Date') {
      return DateTime.tryParse(value['iso'] as String);
    }
    return null;
  }

  factory MessageModel.fromMap(Map<String, dynamic> map) => MessageModel(
        id: (map['id'] ?? map['objectId'] ?? '') as String,
        chatId: map['chatId'] as String? ?? '',
        senderId: map['senderId'] as String? ?? '',
        senderName: map['senderName'] as String? ?? '',
        senderAvatar: map['senderAvatar'] as String? ?? '',
        content: map['content'] as String? ?? '',
        type: MessageType.fromString(map['type'] as String? ?? ''),
        status: MessageStatus.fromString(map['status'] as String? ?? ''),
        mediaUrl: map['mediaUrl'] as String?,
        duration: map['duration'] as int?,
        giftId: map['giftId'] as String?,
        isDeleted: map['isDeleted'] as bool? ?? false,
        createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
        replyToId: map['replyToId'] as String?,
        replyToContent: map['replyToContent'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'chatId': chatId,
        'senderId': senderId,
        'senderName': senderName,
        'senderAvatar': senderAvatar,
        'content': content,
        'type': type.name,
        'status': status.name,
        'mediaUrl': mediaUrl,
        'duration': duration,
        'giftId': giftId,
        'isDeleted': isDeleted,
        'createdAt': createdAt.toIso8601String(),
        'replyToId': replyToId,
        'replyToContent': replyToContent,
      };

  // ─── copyWith ───────────────────────────────────────────────────────────────

  MessageModel copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? senderName,
    String? senderAvatar,
    String? content,
    MessageType? type,
    MessageStatus? status,
    String? mediaUrl,
    int? duration,
    String? giftId,
    bool? isDeleted,
    DateTime? createdAt,
    String? replyToId,
    String? replyToContent,
  }) =>
      MessageModel(
        id: id ?? this.id,
        chatId: chatId ?? this.chatId,
        senderId: senderId ?? this.senderId,
        senderName: senderName ?? this.senderName,
        senderAvatar: senderAvatar ?? this.senderAvatar,
        content: content ?? this.content,
        type: type ?? this.type,
        status: status ?? this.status,
        mediaUrl: mediaUrl ?? this.mediaUrl,
        duration: duration ?? this.duration,
        giftId: giftId ?? this.giftId,
        isDeleted: isDeleted ?? this.isDeleted,
        createdAt: createdAt ?? this.createdAt,
        replyToId: replyToId ?? this.replyToId,
        replyToContent: replyToContent ?? this.replyToContent,
      );
}
