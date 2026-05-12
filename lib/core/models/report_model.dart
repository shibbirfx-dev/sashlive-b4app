/// Report model for user/content reporting
class ReportModel {
  final String id;
  final String reporterId;
  final String reporterName;
  final String targetId; // User ID, post ID, live ID, etc.
  final String targetType; // 'user', 'post', 'live', 'vlog', 'comment'
  final String targetName; // Name of the reported entity
  final String reason;
  final String? description;
  final List<String> evidenceUrls; // Screenshots/images
  final bool blockUser;
  final String status; // 'pending', 'reviewed', 'resolved', 'dismissed'
  final DateTime createdAt;
  final DateTime? reviewedAt;

  ReportModel({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    required this.targetId,
    required this.targetType,
    required this.targetName,
    required this.reason,
    this.description,
    this.evidenceUrls = const [],
    this.blockUser = false,
    this.status = 'pending',
    required this.createdAt,
    this.reviewedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reporterId': reporterId,
      'reporterName': reporterName,
      'targetId': targetId,
      'targetType': targetType,
      'targetName': targetName,
      'reason': reason,
      'description': description,
      'evidenceUrls': evidenceUrls,
      'blockUser': blockUser,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'reviewedAt': reviewedAt?.toIso8601String(),
    };
  }

  factory ReportModel.fromMap(Map<String, dynamic> map) {
    return ReportModel(
      id: (map['id'] as String?) ?? '',
      reporterId: (map['reporterId'] as String?) ?? '',
      reporterName: (map['reporterName'] as String?) ?? '',
      targetId: (map['targetId'] as String?) ?? '',
      targetType: (map['targetType'] as String?) ?? '',
      targetName: (map['targetName'] as String?) ?? '',
      reason: (map['reason'] as String?) ?? '',
      description: map['description'] as String?,
      evidenceUrls: List<String>.from(map['evidenceUrls'] as Iterable? ?? []),
      blockUser: (map['blockUser'] as bool?) ?? false,
      status: (map['status'] as String?) ?? 'pending',
      createdAt: DateTime.parse(map['createdAt'] as String),
      reviewedAt:
          map['reviewedAt'] != null ? DateTime.parse(map['reviewedAt'] as String) : null,
    );
  }

  ReportModel copyWith({
    String? id,
    String? reporterId,
    String? reporterName,
    String? targetId,
    String? targetType,
    String? targetName,
    String? reason,
    String? description,
    List<String>? evidenceUrls,
    bool? blockUser,
    String? status,
    DateTime? createdAt,
    DateTime? reviewedAt,
  }) {
    return ReportModel(
      id: id ?? this.id,
      reporterId: reporterId ?? this.reporterId,
      reporterName: reporterName ?? this.reporterName,
      targetId: targetId ?? this.targetId,
      targetType: targetType ?? this.targetType,
      targetName: targetName ?? this.targetName,
      reason: reason ?? this.reason,
      description: description ?? this.description,
      evidenceUrls: evidenceUrls ?? this.evidenceUrls,
      blockUser: blockUser ?? this.blockUser,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }
}
