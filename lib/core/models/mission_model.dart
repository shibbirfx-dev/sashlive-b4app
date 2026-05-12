/// Mission model 
library;

class MissionModel {
  final String id;
  final String type; // 'daily', 'weekly', 'bonus', 'special'
  final String category; // 'live', 'gift', 'follow', 'share', 'comment', 'watch'
  final String title;
  final String description;
  final String? instructions;
  final int target;
  final int progress;
  final int reward;
  final int? bonusReward;
  final bool isCompleted;
  final bool isClaimed;

  MissionModel({
    required this.id,
    required this.type,
    required this.category,
    required this.title,
    required this.description,
    this.instructions,
    required this.target,
    required this.progress,
    required this.reward,
    this.bonusReward,
    required this.isCompleted,
    required this.isClaimed,
  });

  factory MissionModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return MissionModel(
      id: id ?? map['id'] ?? '',
      type: map['type'] ?? '',
      category: map['category'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      instructions: map['instructions'],
      target: map['target'] ?? 0,
      progress: map['progress'] ?? 0,
      reward: map['reward'] ?? 0,
      bonusReward: map['bonusReward'],
      isCompleted: map['isCompleted'] ?? false,
      isClaimed: map['isClaimed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'category': category,
      'title': title,
      'description': description,
      'instructions': instructions,
      'target': target,
      'progress': progress,
      'reward': reward,
      'bonusReward': bonusReward,
      'isCompleted': isCompleted,
      'isClaimed': isClaimed,
    };
  }

  MissionModel copyWith({
    String? id,
    String? type,
    String? category,
    String? title,
    String? description,
    String? instructions,
    int? target,
    int? progress,
    int? reward,
    int? bonusReward,
    bool? isCompleted,
    bool? isClaimed,
  }) {
    return MissionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      category: category ?? this.category,
      title: title ?? this.title,
      description: description ?? this.description,
      instructions: instructions ?? this.instructions,
      target: target ?? this.target,
      progress: progress ?? this.progress,
      reward: reward ?? this.reward,
      bonusReward: bonusReward ?? this.bonusReward,
      isCompleted: isCompleted ?? this.isCompleted,
      isClaimed: isClaimed ?? this.isClaimed,
    );
  }
}
