import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../utils/constants.dart';
import '../models/hearing_response_model.dart';
import '../models/test_result_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';

class ResultScreen extends StatefulWidget {
  final List<HearingResponse> responses;
  final int age;

  const ResultScreen({
    super.key,
    required this.responses,
    required this.age,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  TestResultModel? _result;
  bool _isLoading = true;
  String _userName = 'Sara Khan';
  String _userEmail = 'sara.khan@gmail.com';

  @override
  void initState() {
    super.initState();
    _processResults();
  }

  String _getAgeGroupName(int age) {
    if (age >= 3 && age <= 10) return 'Child';
    if (age >= 11 && age <= 50) return 'Adult';
    return 'Elderly';
  }

  void _processResults() async {
    int correctAnswers = widget.responses.where((r) => r.isCorrect).length;
    int wrongAnswers = widget.responses.length - correctAnswers;
    double scorePercentage = (correctAnswers / widget.responses.length) * 100;
    
    // Calculate highest level passed (level where user got all 3 correct)
    Map<int, int> correctByLevel = {};
    for (var r in widget.responses) {
      if (!correctByLevel.containsKey(r.level)) correctByLevel[r.level] = 0;
      if (r.isCorrect) correctByLevel[r.level] = correctByLevel[r.level]! + 1;
    }
    
    int highestLevelPassed = 0;
    for (int i = 1; i <= 7; i++) {
      if ((correctByLevel[i] ?? 0) >= 2) { // 2 correct out of 2 = pass level
        highestLevelPassed = i;
      } else {
        break;
      }
    }

    int level1Correct = correctByLevel[1] ?? 0;
    int level2Correct = correctByLevel[2] ?? 0;
    int level3Correct = correctByLevel[3] ?? 0;
    int level4Correct = correctByLevel[4] ?? 0;

    int earlyLevelsCorrect = level1Correct + level2Correct;
    int lateLevelsCorrect = level3Correct + level4Correct;

    String prediction;
    String recommendation;
    double confidence;

    if (correctAnswers >= 10 || lateLevelsCorrect >= 5) {
      prediction = 'Normal Hearing';
      recommendation = 'You have excellent sound recognition across multiple amplitudes. Keep it up!';
      confidence = 0.96;
    } else if (correctAnswers <= 5 || earlyLevelsCorrect <= 3) {
      prediction = 'Severe Hearing Loss';
      recommendation = 'You missed many sound recognitions, even at higher volumes. We strongly recommend consulting an audiologist immediately.';
      confidence = 0.92;
    } else {
      prediction = 'Mild Hearing Loss';
      recommendation = 'You had some difficulty with lower volume sounds. Consider scheduling an audiologist checkup.';
      confidence = 0.89;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;
      final uid = user?.uid ?? 'guest';
      final userEmail = user?.email ?? 'guest@gmail.com';
      String userName = 'Sara Khan';

      if (user != null) {
        final profile = await AuthService().getUserProfile(user.uid);
        if (profile != null) {
          userName = profile.fullName;
        }
      }

      final ageGroup = _getAgeGroupName(widget.age);

      await FirestoreService().saveHearingTest(
        uid: uid,
        userName: userName,
        userEmail: userEmail,
        age: widget.age,
        ageGroup: ageGroup,
        testType: "adaptive_sound_recognition",
        totalQuestions: widget.responses.length,
        correctAnswers: correctAnswers,
        wrongAnswers: wrongAnswers,
        scorePercentage: scorePercentage,
        highestLevelPassed: highestLevelPassed,
        responses: widget.responses.map((r) => r.toMap()).toList(),
        prediction: prediction,
        recommendation: recommendation,
        predictionSource: "rule_based_adaptive",
      );

      TestResultModel newResult = TestResultModel(
        userId: uid,
        dateTime: DateTime.now(),
        age: widget.age,
        responses: widget.responses,
        testType: "adaptive_sound_recognition",
        totalQuestions: widget.responses.length,
        correctAnswers: correctAnswers,
        wrongAnswers: wrongAnswers,
        scorePercentage: scorePercentage,
        highestLevelPassed: highestLevelPassed,
        prediction: prediction,
        confidence: confidence,
        recommendation: recommendation,
        ageGroup: ageGroup,
        predictionSource: "rule_based_adaptive",
      );

      if (mounted) {
        setState(() {
          _userName = userName;
          _userEmail = userEmail;
          _result = newResult;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save test result: ${e.toString()}'),
            backgroundColor: AppColors.accent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildMetadataItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.primary),
              SizedBox(height: 24),
              Text('Analyzing your hearing profile...', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
            ],
          ),
        ),
      );
    }

    final String ageGroup = _getAgeGroupName(widget.age);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Diagnosis Result', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              CustomCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      _result!.prediction.contains('Normal') ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                      size: 80,
                      color: _result!.prediction.contains('Normal') ? AppColors.success : AppColors.accent,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _result!.prediction,
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Score: ${_result!.correctAnswers}/${_result!.totalQuestions} (${_result!.scorePercentage.toStringAsFixed(0)}%)',
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildMetadataItem('Age', '${widget.age} yrs'),
                        Container(width: 1, height: 30, color: AppColors.border),
                        _buildMetadataItem('Group', ageGroup),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      _result!.recommendation,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Level-Wise Performance',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 16),
                    ...[1, 2, 3, 4, 5, 6, 7].map((level) {
                      final levelResponses = widget.responses.where((r) => r.level == level).toList();
                      if (levelResponses.isEmpty) return const SizedBox.shrink();
                      
                      final correct = levelResponses.where((r) => r.isCorrect).length;
                      final total = levelResponses.length;
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Level $level (${(levelResponses.first.amplitude * 100).toInt()}% Vol)',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: (correct >= 2) ? AppColors.success.withOpacity(0.1) : AppColors.accent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$correct / $total',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: (correct >= 2) ? AppColors.success : AppColors.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Done',
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HomeScreen(
                        userName: _userName,
                        userEmail: _userEmail,
                      ),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
