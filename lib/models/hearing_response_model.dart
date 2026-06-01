class HearingResponse {
  final int frequency;
  final int heard;

  final int level;
  final String category;
  final double amplitude;
  final String targetText;
  final String selectedAnswer;
  final bool isCorrect;

  HearingResponse({
    this.frequency = 0,
    this.heard = 0,
    this.level = 0,
    this.category = '',
    this.amplitude = 0.0,
    this.targetText = '',
    this.selectedAnswer = '',
    this.isCorrect = false,
  });

  factory HearingResponse.fromMap(Map<String, dynamic> map) {
    return HearingResponse(
      frequency: map['frequency']?.toInt() ?? 0,
      heard: map['heard']?.toInt() ?? 0,
      level: map['level']?.toInt() ?? 0,
      category: map['category'] ?? '',
      amplitude: map['amplitude']?.toDouble() ?? 0.0,
      targetText: map['targetText'] ?? '',
      selectedAnswer: map['selectedAnswer'] ?? '',
      isCorrect: map['isCorrect'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'frequency': frequency,
      'heard': heard,
      'level': level,
      'category': category,
      'amplitude': amplitude,
      'targetText': targetText,
      'selectedAnswer': selectedAnswer,
      'isCorrect': isCorrect,
    };
  }
}
