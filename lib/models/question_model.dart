class QuestionModel {
  final String id;
  final String roomId;
  final String pertanyaan;
  final String pilihanA;
  final String pilihanB;
  final String pilihanC;
  final String pilihanD;
  final String jawabanBenar;
  final int poin;

  QuestionModel({
    required this.id,
    required this.roomId,
    required this.pertanyaan,
    required this.pilihanA,
    required this.pilihanB,
    required this.pilihanC,
    required this.pilihanD,
    required this.jawabanBenar,
    required this.poin,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'] as String,
      roomId: json['room_id'] as String,
      pertanyaan: json['pertanyaan'] as String,
      pilihanA: json['pilihan_a'] as String,
      pilihanB: json['pilihan_b'] as String,
      pilihanC: json['pilihan_c'] as String,
      pilihanD: json['pilihan_d'] as String,
      jawabanBenar: json['jawaban_benar'] as String,
      poin: json['poin'] as int? ?? 10,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'room_id': roomId,
      'pertanyaan': pertanyaan,
      'pilihan_a': pilihanA,
      'pilihan_b': pilihanB,
      'pilihan_c': pilihanC,
      'pilihan_d': pilihanD,
      'jawaban_benar': jawabanBenar,
      'poin': poin,
    };
  }
}
