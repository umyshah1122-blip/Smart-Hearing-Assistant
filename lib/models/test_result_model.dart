import 'hearing_response_model.dart';

class TestResultModel {
  final String? id;
  final String userId;
  final DateTime dateTime;
  final int age;
  final List<HearingResponse> responses;
  final String testType;
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final double scorePercentage;
  final int highestLevelPassed;
  final String prediction;
  final double confidence;
  final String recommendation;
  final String ageGroup;
  final String predictionSource;

  TestResultModel({
    this.id,
    required this.userId,
    required this.dateTime,
    required this.age,
    required this.responses,
    this.testType = 'frequency_test',
    this.totalQuestions = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.scorePercentage = 0.0,
    this.highestLevelPassed = 0,
    required this.prediction,
    required this.confidence,
    required this.recommendation,
    required this.ageGroup,
    required this.predictionSource,
  });

  factory TestResultModel.fromMap(Map<String, dynamic> map, String id) {
    var responsesList = map['responses'] as List? ?? [];
    
    DateTime dt = DateTime.now();
    if (map['createdAt'] != null) {
      final ca = map['createdAt'];
      if (ca.runtimeType.toString().contains('Timestamp')) {
        try {
          dt = (ca as dynamic).toDate();
        } catch (_) {}
      } else {
        dt = DateTime.tryParse(ca.toString()) ?? dt;
      }
    } else if (map['dateTime'] != null) {
      dt = DateTime.tryParse(map['dateTime'].toString()) ?? dt;
    }

    return TestResultModel(
      id: id,
      userId: map['uid'] ?? map['userId'] ?? '',
      dateTime: dt,
      age: map['age']?.toInt() ?? 0,
      responses: responsesList.map((x) => HearingResponse.fromMap(Map<String, dynamic>.from(x))).toList(),
      testType: map['testType'] ?? 'frequency_test',
      totalQuestions: map['totalQuestions']?.toInt() ?? 0,
      correctAnswers: map['correctAnswers']?.toInt() ?? 0,
      wrongAnswers: map['wrongAnswers']?.toInt() ?? 0,
      scorePercentage: map['scorePercentage']?.toDouble() ?? 0.0,
      highestLevelPassed: map['highestLevelPassed']?.toInt() ?? 0,
      prediction: map['prediction'] ?? 'Unknown',
      confidence: map['confidence']?.toDouble() ?? 0.0,
      recommendation: map['recommendation'] ?? '',
      ageGroup: map['ageGroup'] ?? '',
      predictionSource: map['predictionSource'] ?? 'rule_based',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'dateTime': dateTime.toIso8601String(),
      'age': age,
      'responses': responses.map((x) => x.toMap()).toList(),
      'testType': testType,
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'wrongAnswers': wrongAnswers,
      'scorePercentage': scorePercentage,
      'highestLevelPassed': highestLevelPassed,
      'prediction': prediction,
      'confidence': confidence,
      'recommendation': recommendation,
      'ageGroup': ageGroup,
      'predictionSource': predictionSource,
    };
  }
}
