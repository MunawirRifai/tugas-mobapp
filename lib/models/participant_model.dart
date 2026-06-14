class ParticipantModel {
  final String id;
  final String roomId;
  final String userId;
  final String username;
  final int score;
  final DateTime joinedAt;

  ParticipantModel({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.username,
    required this.score,
    required this.joinedAt,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) {
    return ParticipantModel(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String,
      score: json['score'] as int? ?? 0,
      joinedAt: DateTime.parse(json['joined_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'user_id': userId,
      'username': username,
      'score': score,
      'joined_at': joinedAt.toIso8601String(),
    };
  }
}
