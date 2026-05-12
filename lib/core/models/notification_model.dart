class NotificationModel {
  final String id;
  final String type; // 'gift', 'follow', 'like', 'comment', 'live', 'pk', 'system'
  final String title;
  final String body;
  final String? avatar;
  final DateTime time;
  final bool isRead;
  final String? action;
  final bool claimable;
  final bool claimed;

  NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.avatar,
    required this.time,
    required this.isRead,
    this.action,
    this.claimable = false,
    this.claimed = false,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return NotificationModel(
      id: id ?? map['id'] ?? '',
      type: map['type'] ?? '',
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      avatar: map['avatar'],
      time: map['time'] is DateTime 
          ? map['time'] 
          : (map['time'] != null ? DateTime.parse(map['time'].toString()) : DateTime.now()),
      isRead: map['isRead'] ?? false,
      action: map['action'],
      claimable: map['claimable'] ?? false,
      claimed: map['claimed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'body': body,
      'avatar': avatar,
      'time': time.toIso8601String(),
      'isRead': isRead,
      'action': action,
      'claimable': claimable,
      'claimed': claimed,
    };
  }

  NotificationModel copyWith({
    String? id,
    String? type,
    String? title,
    String? body,
    String? avatar,
    DateTime? time,
    bool? isRead,
    String? action,
    bool? claimable,
    bool? claimed,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      avatar: avatar ?? this.avatar,
      time: time ?? this.time,
      isRead: isRead ?? this.isRead,
      action: action ?? this.action,
      claimable: claimable ?? this.claimable,
      claimed: claimed ?? this.claimed,
    );
  }
}
