class BuzzerLogModel {
  final String id;
  final String roomId;
  final String questionId;
  final String userId;
  final String username;
  final DateTime pressedAt;

  BuzzerLogModel({
    required this.id,
    required this.roomId,
    required this.questionId,
    required this.userId,
    required this.username,
    required this.pressedAt,
  });

  factory BuzzerLogModel.fromJson(Map<String, dynamic> json) {
    return BuzzerLogModel(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      questionId: json['question_id'] as String,
      userId: json['user_id'] as String,
      username: json['username'] as String,
      pressedAt: DateTime.parse(json['pressed_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'question_id': questionId,
      'user_id': userId,
      'username': username,
      'pressed_at': pressedAt.toIso8601String(),
    };
  }
}
