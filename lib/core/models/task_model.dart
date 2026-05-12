

/// The type of task, determining its reset cadence.
enum TaskType {
  /// Resets every day.
  daily,

  /// Resets every week.
  weekly,

  /// One-time permanent achievement.
  achievement,
}

/// The lifecycle status of a task for the current user.
enum TaskStatus {
  /// Task has not been started yet.
  pending,

  /// Task is in progress (currentValue > 0 but < targetValue).
  inProgress,

  /// Task target has been reached; reward is ready to claim.
  completed,

  /// Reward has been claimed by the user.
  claimed,
}

/// Represents a platform task (daily, weekly, or achievement) that a user can
/// complete to earn Coins and Diamonds.
///
/// Requirements: Req 20
class TaskModel {
  /// Unique task identifier.
  final String id;

  /// Display title shown to the user.
  final String title;

  /// Longer description explaining how to complete the task.
  final String description;

  /// Category of the task (daily / weekly / achievement).
  final TaskType type;

  /// Current lifecycle status of the task for this user.
  final TaskStatus status;

  /// The target value the user must reach to complete the task.
  final int targetValue;

  /// The user's current progress toward [targetValue].
  final int currentValue;

  /// Coin reward granted when the task is claimed.
  final int rewardCoins;

  /// Diamond reward granted when the task is claimed.
  final int rewardDiamonds;

  /// Optional expiry timestamp. `null` for achievements that never expire.
  final DateTime? expiresAt;

  /// Optional URL for the task's icon image.
  final String? iconUrl;

  /// When this task record was created in Firestore.
  final DateTime createdAt;

  // ── Legacy / internal fields kept for backward-compatibility ──────────────

  /// Timestamp when the user completed the task (optional).
  final DateTime? completedAt;

  /// Timestamp when the user claimed the reward (optional).
  final DateTime? claimedAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetValue,
    required this.createdAt,
    this.status = TaskStatus.pending,
    this.currentValue = 0,
    this.rewardCoins = 0,
    this.rewardDiamonds = 0,
    this.expiresAt,
    this.iconUrl,
    this.completedAt,
    this.claimedAt,
  });

  // ── Serialisation ─────────────────────────────────────────────────────────

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is Map && value['__type'] == 'Date') {
      return DateTime.tryParse(value['iso'] as String);
    }
    return null;
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: (map['id'] ?? map['objectId'] ?? '') as String,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      type: TaskType.values.firstWhere(
        (e) => e.name == (map['type'] as String? ?? ''),
        orElse: () => TaskType.daily,
      ),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == (map['status'] as String? ?? ''),
        orElse: () => TaskStatus.pending,
      ),
      targetValue: (map['targetValue'] as num?)?.toInt() ?? 0,
      currentValue: (map['currentValue'] as num?)?.toInt() ?? 0,
      rewardCoins: (map['rewardCoins'] as num?)?.toInt() ?? 0,
      rewardDiamonds: (map['rewardDiamonds'] as num?)?.toInt() ?? 0,
      expiresAt: _parseDate(map['expiresAt']),
      iconUrl: map['iconUrl'] as String?,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      completedAt: _parseDate(map['completedAt']),
      claimedAt: _parseDate(map['claimedAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'status': status.name,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'rewardCoins': rewardCoins,
      'rewardDiamonds': rewardDiamonds,
      'expiresAt': expiresAt?.toIso8601String(),
      'iconUrl': iconUrl,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'claimedAt': claimedAt?.toIso8601String(),
    };
  }

  // ── Computed properties ───────────────────────────────────────────────────

  /// Completion ratio in the range [0.0, 1.0].
  ///
  /// Returns `0.0` when [targetValue] is zero to avoid division by zero.
  double get progress {
    if (targetValue <= 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  /// Whether the task has passed its [expiresAt] deadline.
  ///
  /// Always `false` for tasks without an expiry (e.g. achievements).
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  /// Whether the user has reached the target value.
  bool get isCompleted => currentValue >= targetValue;

  /// Whether the reward is ready to be claimed.
  bool get canClaim => isCompleted && status == TaskStatus.completed;

  // ── copyWith ──────────────────────────────────────────────────────────────

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    TaskType? type,
    TaskStatus? status,
    int? targetValue,
    int? currentValue,
    int? rewardCoins,
    int? rewardDiamonds,
    DateTime? expiresAt,
    String? iconUrl,
    DateTime? createdAt,
    DateTime? completedAt,
    DateTime? claimedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      rewardCoins: rewardCoins ?? this.rewardCoins,
      rewardDiamonds: rewardDiamonds ?? this.rewardDiamonds,
      expiresAt: expiresAt ?? this.expiresAt,
      iconUrl: iconUrl ?? this.iconUrl,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      claimedAt: claimedAt ?? this.claimedAt,
    );
  }

  // ── Default seed data ─────────────────────────────────────────────────────

  /// Returns a set of default daily tasks used for mock/seed data.
  static List<TaskModel> getDefaultDailyTasks() {
    final now = DateTime.now();
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

    return [
      TaskModel(
        id: 'daily_login',
        title: 'Daily Login',
        description: 'Login to the app',
        type: TaskType.daily,
        targetValue: 1,
        currentValue: 1,
        status: TaskStatus.completed,
        rewardCoins: 100,
        expiresAt: endOfDay,
        createdAt: now,
      ),
      TaskModel(
        id: 'daily_watch_live',
        title: 'Watch Live',
        description: 'Watch a live stream for 10 minutes',
        type: TaskType.daily,
        targetValue: 600,
        currentValue: 240,
        rewardCoins: 200,
        expiresAt: endOfDay,
        createdAt: now,
      ),
      TaskModel(
        id: 'daily_send_gift',
        title: 'Send Gift',
        description: 'Send 5 gifts to streamers',
        type: TaskType.daily,
        targetValue: 5,
        currentValue: 2,
        rewardCoins: 300,
        expiresAt: endOfDay,
        createdAt: now,
      ),
      TaskModel(
        id: 'daily_comment',
        title: 'Comment',
        description: 'Send 10 comments in live rooms',
        type: TaskType.daily,
        targetValue: 10,
        currentValue: 10,
        status: TaskStatus.completed,
        rewardCoins: 150,
        expiresAt: endOfDay,
        createdAt: now,
      ),
      TaskModel(
        id: 'daily_share',
        title: 'Share',
        description: 'Share a live stream',
        type: TaskType.daily,
        targetValue: 1,
        rewardCoins: 100,
        expiresAt: endOfDay,
        createdAt: now,
      ),
    ];
  }

  /// Returns a set of default weekly tasks used for mock/seed data.
  static List<TaskModel> getDefaultWeeklyTasks() {
    final now = DateTime.now();
    // Expires at end of the current week (Sunday 23:59:59)
    final daysUntilSunday = DateTime.sunday - now.weekday;
    final endOfWeek = DateTime(
      now.year,
      now.month,
      now.day + daysUntilSunday,
      23,
      59,
      59,
    );

    return [
      TaskModel(
        id: 'weekly_go_live',
        title: 'Go Live',
        description: 'Host 3 live streams this week',
        type: TaskType.weekly,
        targetValue: 3,
        currentValue: 1,
        rewardCoins: 1000,
        rewardDiamonds: 50,
        expiresAt: endOfWeek,
        createdAt: now,
      ),
      TaskModel(
        id: 'weekly_invite_friends',
        title: 'Invite Friends',
        description: 'Invite 5 friends to join SashLive',
        type: TaskType.weekly,
        targetValue: 5,
        currentValue: 2,
        rewardCoins: 800,
        expiresAt: endOfWeek,
        createdAt: now,
      ),
      TaskModel(
        id: 'weekly_send_gifts',
        title: 'Gift Spree',
        description: 'Send 30 gifts to streamers this week',
        type: TaskType.weekly,
        targetValue: 30,
        currentValue: 12,
        rewardCoins: 600,
        rewardDiamonds: 20,
        expiresAt: endOfWeek,
        createdAt: now,
      ),
      TaskModel(
        id: 'weekly_watch_hours',
        title: 'Dedicated Viewer',
        description: 'Watch 2 hours of live streams this week',
        type: TaskType.weekly,
        targetValue: 7200,
        currentValue: 3600,
        rewardCoins: 500,
        expiresAt: endOfWeek,
        createdAt: now,
      ),
      TaskModel(
        id: 'weekly_top_up',
        title: 'Top Up',
        description: 'Recharge SashCoins once this week',
        type: TaskType.weekly,
        targetValue: 1,
        rewardCoins: 400,
        rewardDiamonds: 10,
        expiresAt: endOfWeek,
        createdAt: now,
      ),
    ];
  }

  /// Returns a set of default achievements used for mock/seed data.
  static List<TaskModel> getDefaultAchievements() {
    final now = DateTime.now();

    return [
      TaskModel(
        id: 'ach_first_live',
        title: 'First Broadcast',
        description: 'Host your very first live stream',
        type: TaskType.achievement,
        targetValue: 1,
        currentValue: 1,
        status: TaskStatus.claimed,
        rewardCoins: 500,
        rewardDiamonds: 25,
        createdAt: now,
        claimedAt: now.subtract(const Duration(days: 3)),
      ),
      TaskModel(
        id: 'ach_100_followers',
        title: '100 Followers',
        description: 'Reach 100 followers on your profile',
        type: TaskType.achievement,
        targetValue: 100,
        currentValue: 100,
        status: TaskStatus.completed,
        rewardCoins: 1000,
        rewardDiamonds: 50,
        createdAt: now,
      ),
      TaskModel(
        id: 'ach_1000_followers',
        title: '1,000 Followers',
        description: 'Reach 1,000 followers on your profile',
        type: TaskType.achievement,
        targetValue: 1000,
        currentValue: 100,
        rewardCoins: 5000,
        rewardDiamonds: 200,
        createdAt: now,
      ),
      TaskModel(
        id: 'ach_gift_master',
        title: 'Gift Master',
        description: 'Send a total of 100 gifts to streamers',
        type: TaskType.achievement,
        targetValue: 100,
        currentValue: 14,
        rewardCoins: 2000,
        rewardDiamonds: 100,
        createdAt: now,
      ),
      TaskModel(
        id: 'ach_7_day_streak',
        title: '7-Day Streak',
        description: 'Log in for 7 consecutive days',
        type: TaskType.achievement,
        targetValue: 7,
        currentValue: 4,
        rewardCoins: 1500,
        rewardDiamonds: 75,
        createdAt: now,
      ),
    ];
  }
}
