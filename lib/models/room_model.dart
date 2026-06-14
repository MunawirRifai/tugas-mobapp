class RoomModel {
  final String id;
  final String code;
  final String hostId;
  final String name;
  final String status;
  final String? currentQuestionId;
  final int currentQuestionIndex;
  final bool buzzerLocked;
  final String? buzzerWinnerId;
  final String? buzzerWinnerName;
  final bool answerSubmitted;
  final bool? answerCorrect;
  final DateTime createdAt;

  RoomModel({
    required this.id,
    required this.code,
    required this.hostId,
    required this.name,
    required this.status,
    this.currentQuestionId,
    required this.currentQuestionIndex,
    required this.buzzerLocked,
    this.buzzerWinnerId,
    this.buzzerWinnerName,
    required this.answerSubmitted,
    this.answerCorrect,
    required this.createdAt,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    return RoomModel(
      id: json['id'] as String,
      code: json['code'] as String,
      hostId: json['host_id'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      currentQuestionId: json['current_question_id'] as String?,
      currentQuestionIndex: json['current_question_index'] as int? ?? 0,
      buzzerLocked: json['buzzer_locked'] as bool? ?? false,
      buzzerWinnerId: json['buzzer_winner_id'] as String?,
      buzzerWinnerName: json['buzzer_winner_name'] as String?,
      answerSubmitted: json['answer_submitted'] as bool? ?? false,
      answerCorrect: json['answer_correct'] as bool?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'host_id': hostId,
      'name': name,
      'status': status,
      'current_question_id': currentQuestionId,
      'current_question_index': currentQuestionIndex,
      'buzzer_locked': buzzerLocked,
      'buzzer_winner_id': buzzerWinnerId,
      'buzzer_winner_name': buzzerWinnerName,
      'answer_submitted': answerSubmitted,
      'answer_correct': answerCorrect,
      'created_at': createdAt.toIso8601String(),
    };
  }

  RoomModel copyWith({
    String? id,
    String? code,
    String? hostId,
    String? name,
    String? status,
    String? currentQuestionId,
    int? currentQuestionIndex,
    bool? buzzerLocked,
    String? buzzerWinnerId,
    String? buzzerWinnerName,
    bool? answerSubmitted,
    bool? answerCorrect,
    DateTime? createdAt,
  }) {
    return RoomModel(
      id: id ?? this.id,
      code: code ?? this.code,
      hostId: hostId ?? this.hostId,
      name: name ?? this.name,
      status: status ?? this.status,
      currentQuestionId: currentQuestionId ?? this.currentQuestionId,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      buzzerLocked: buzzerLocked ?? this.buzzerLocked,
      buzzerWinnerId: buzzerWinnerId ?? this.buzzerWinnerId,
      buzzerWinnerName: buzzerWinnerName ?? this.buzzerWinnerName,
      answerSubmitted: answerSubmitted ?? this.answerSubmitted,
      answerCorrect: answerCorrect ?? this.answerCorrect,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
