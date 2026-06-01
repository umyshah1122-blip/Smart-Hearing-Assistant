import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/test_result_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Save hearing test result with ML-ready fields
  Future<void> saveHearingTest({
    required String uid,
    required String userName,
    required String userEmail,
    required int age,
    required String ageGroup,
    required String testType,
    required int totalQuestions,
    required int correctAnswers,
    required int wrongAnswers,
    required double scorePercentage,
    required int highestLevelPassed,
    required List<Map<String, dynamic>> responses,
    required String prediction,
    required String recommendation,
    String predictionSource = "rule_based",
    String mlStatus = "fallback_rule_based_until_model_training",
  }) async {
    try {
      await _firestore.collection('hearing_tests').add({
        'uid': uid,
        'userName': userName,
        'userEmail': userEmail,
        'age': age,
        'ageGroup': ageGroup,
        'testType': testType,
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'wrongAnswers': wrongAnswers,
        'scorePercentage': scorePercentage,
        'highestLevelPassed': highestLevelPassed,
        'responses': responses,
        'prediction': prediction,
        'recommendation': recommendation,
        'predictionSource': predictionSource,
        'mlStatus': mlStatus,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Error saving hearing test: $e");
      rethrow;
    }
  }

  // Get user test history without orderBy in query to avoid index error
  Stream<List<TestResultModel>> getUserHistory(String userId) {
    return _firestore
        .collection('hearing_tests')
        .where('uid', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TestResultModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get all users stream for Admin Dashboard statistics
  Stream<List<UserModel>> getAllUsersStream() {
    return _firestore
        .collection('users')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return UserModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Get all hearing tests stream for Admin Dashboard statistics
  Stream<List<TestResultModel>> getAllHearingTestsStream() {
    return _firestore
        .collection('hearing_tests')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TestResultModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }
}
