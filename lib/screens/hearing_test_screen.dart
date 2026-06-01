import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../utils/constants.dart';
import '../models/hearing_response_model.dart';
import 'result_screen.dart';

class SoundPrompt {
  final String label;
  final Color color;
  final IconData icon;

  SoundPrompt({
    required this.label,
    required this.color,
    required this.icon,
  });
}

class HearingTestScreen extends StatefulWidget {
  final int age;

  const HearingTestScreen({
    super.key,
    required this.age,
  });

  @override
  State<HearingTestScreen> createState() => _HearingTestScreenState();
}

class _HearingTestScreenState extends State<HearingTestScreen> {
  late FlutterTts flutterTts;
  int _currentQuestionIndex = 0;
  final int _totalQuestions = 14;
  bool _isSoundPlayed = false;

  final Map<int, Map<String, dynamic>> _levelData = {
    1: {
      'category': 'Shapes and Colors',
      'vol': 1.0,
      'prompts': [
        SoundPrompt(label: "Blue Circle", color: Colors.blue, icon: Icons.circle),
        SoundPrompt(label: "Red Square", color: Colors.red, icon: Icons.square),
        SoundPrompt(label: "Green Triangle", color: Colors.green, icon: Icons.change_history),
        SoundPrompt(label: "Yellow Star", color: Colors.amber, icon: Icons.star),
      ]
    },
    2: {
      'category': 'Simple Daily Actions',
      'vol': 0.84,
      'prompts': [
        SoundPrompt(label: "Clap Hands", color: Colors.purple, icon: Icons.sign_language),
        SoundPrompt(label: "Raise Hand", color: Colors.teal, icon: Icons.pan_tool),
        SoundPrompt(label: "Close Eyes", color: Colors.indigo, icon: Icons.visibility_off),
        SoundPrompt(label: "Open Door", color: Colors.brown, icon: Icons.door_front_door),
      ]
    },
    3: {
      'category': 'Body and Hearing Related Words',
      'vol': 0.68,
      'prompts': [
        SoundPrompt(label: "Left Ear", color: Colors.deepOrange, icon: Icons.hearing),
        SoundPrompt(label: "Right Ear", color: Colors.deepOrange, icon: Icons.hearing),
        SoundPrompt(label: "Open Mouth", color: Colors.pink, icon: Icons.face),
        SoundPrompt(label: "Touch Nose", color: Colors.orange, icon: Icons.emoji_people),
      ]
    },
    4: {
      'category': 'Short Doctor/Audiology Instructions',
      'vol': 0.52,
      'prompts': [
        SoundPrompt(label: "Touch Your Ear", color: Colors.blueGrey, icon: Icons.touch_app),
        SoundPrompt(label: "Look Left", color: Colors.cyan, icon: Icons.turn_left),
        SoundPrompt(label: "Say Hello", color: Colors.lightGreen, icon: Icons.record_voice_over),
        SoundPrompt(label: "Point Up", color: Colors.redAccent, icon: Icons.arrow_upward),
      ]
    },
    5: {
      'category': 'Shapes and Colors',
      'vol': 0.36,
      'prompts': [
        SoundPrompt(label: "Blue Circle", color: Colors.blue, icon: Icons.circle),
        SoundPrompt(label: "Red Square", color: Colors.red, icon: Icons.square),
        SoundPrompt(label: "Green Triangle", color: Colors.green, icon: Icons.change_history),
        SoundPrompt(label: "Yellow Star", color: Colors.amber, icon: Icons.star),
      ]
    },
    6: {
      'category': 'Simple Daily Actions',
      'vol': 0.20,
      'prompts': [
        SoundPrompt(label: "Clap Hands", color: Colors.purple, icon: Icons.sign_language),
        SoundPrompt(label: "Raise Hand", color: Colors.teal, icon: Icons.pan_tool),
        SoundPrompt(label: "Close Eyes", color: Colors.indigo, icon: Icons.visibility_off),
        SoundPrompt(label: "Open Door", color: Colors.brown, icon: Icons.door_front_door),
      ]
    },
    7: {
      'category': 'Body and Hearing Related Words',
      'vol': 0.05,
      'prompts': [
        SoundPrompt(label: "Left Ear", color: Colors.deepOrange, icon: Icons.hearing),
        SoundPrompt(label: "Right Ear", color: Colors.deepOrange, icon: Icons.hearing),
        SoundPrompt(label: "Open Mouth", color: Colors.pink, icon: Icons.face),
        SoundPrompt(label: "Touch Nose", color: Colors.orange, icon: Icons.emoji_people),
      ]
    },
  };

  late List<Map<String, dynamic>> _testSequence;
  List<SoundPrompt> _currentOptions = [];
  final List<HearingResponse> _responses = [];

  @override
  void initState() {
    super.initState();
    _initTts();
    _generateSequence();
    _generateOptionsForCurrentQuestion();
  }

  void _initTts() {
    flutterTts = FlutterTts();
    flutterTts.setLanguage("en-US");
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  void _generateSequence() {
    final rand = Random();
    _testSequence = [];

    for (int level = 1; level <= 7; level++) {
      var data = _levelData[level]!;
      List<SoundPrompt> levelPrompts = List.from(data['prompts']);
      
      String? lastPrompt;

      for (int i = 0; i < 2; i++) {
        SoundPrompt prompt;
        int tryCount = 0;
        do {
          prompt = levelPrompts[rand.nextInt(levelPrompts.length)];
          tryCount++;
        } while (prompt.label == lastPrompt && tryCount < 10);
        
        lastPrompt = prompt.label;
        
        _testSequence.add({
          'level': level,
          'category': data['category'],
          'amplitude': data['vol'],
          'target': prompt,
        });
      }
    }
  }

  void _generateOptionsForCurrentQuestion() {
    final currentTest = _testSequence[_currentQuestionIndex];
    final target = currentTest['target'] as SoundPrompt;
    final int level = currentTest['level'] as int;
    final List<SoundPrompt> categoryPrompts = _levelData[level]!['prompts'];
    
    final rand = Random();
    
    Set<SoundPrompt> options = {target};
    while (options.length < 4 && options.length < categoryPrompts.length) {
      options.add(categoryPrompts[rand.nextInt(categoryPrompts.length)]);
    }
    
    _currentOptions = options.toList();
    _currentOptions.shuffle(rand);
  }

  Future<void> _playSound() async {
    try {
      final currentTest = _testSequence[_currentQuestionIndex];
      final target = currentTest['target'] as SoundPrompt;
      final amplitude = currentTest['amplitude'] as double;

      await flutterTts.stop();
      await flutterTts.setLanguage("en-US");
      await flutterTts.setSpeechRate(0.42);
      await flutterTts.setPitch(1.0);
      await flutterTts.setVolume(amplitude);

      String phrase = "Listen carefully. ${target.label}.";
      await flutterTts.speak(phrase);
      if (mounted) {
        setState(() {
          _isSoundPlayed = true;
        });
      }
    } catch (e) {
      debugPrint("TTS error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Unable to play sound. Please try again.")),
        );
      }
    }
  }

  void _selectAnswer(SoundPrompt selected) {
    if (!_isSoundPlayed) return;
    final currentTest = _testSequence[_currentQuestionIndex];
    final target = currentTest['target'] as SoundPrompt;
    
    bool isCorrect = selected.label == target.label;

    _responses.add(HearingResponse(
      level: currentTest['level'] as int,
      category: currentTest['category'] as String,
      amplitude: currentTest['amplitude'] as double,
      targetText: target.label,
      selectedAnswer: selected.label,
      isCorrect: isCorrect,
    ));

    if (_currentQuestionIndex < _totalQuestions - 1) {
      setState(() {
        _isSoundPlayed = false;
        _currentQuestionIndex++;
        _generateOptionsForCurrentQuestion();
      });
    } else {
      _finishTest();
    }
  }

  void _finishTest() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          responses: _responses,
          age: widget.age,
        ),
      ),
    );
  }

  String get _ageGroup {
    if (widget.age >= 3 && widget.age <= 10) return 'Child';
    if (widget.age >= 11 && widget.age <= 50) return 'Adult';
    return 'Elderly';
  }

  @override
  Widget build(BuildContext context) {
    final String group = _ageGroup;

    if (group == 'Child') {
      return _buildChildUI();
    } else if (group == 'Elderly') {
      return _buildElderlyUI();
    } else {
      return _buildAdultUI();
    }
  }

  Widget _buildChildUI() {
    final currentTest = _testSequence[_currentQuestionIndex];
    final int level = currentTest['level'] as int;
    final double amplitude = currentTest['amplitude'] as double;
    final int displayVol = (amplitude * 100).toInt();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F7F1),
      appBar: AppBar(
        title: const Text('Sound Explorer! 🎈', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _totalQuestions,
                  backgroundColor: Colors.orange.shade100,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
                  minHeight: 16,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Level $level of 7 ✨  •  Question ${_currentQuestionIndex + 1} of $_totalQuestions',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange.shade800),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(color: Colors.orange.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10)),
                  ],
                  border: Border.all(color: Colors.orange.shade200, width: 3),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.volume_up_rounded, size: 48, color: Colors.orange),
                    const SizedBox(height: 16),
                    const Text(
                      'Listen to the magic voice!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sound Magic: $displayVol%',
                      style: TextStyle(fontSize: 16, color: Colors.orange.shade600, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 3,
                  ),
                  onPressed: _playSound,
                  icon: const Icon(Icons.play_circle_filled, size: 28),
                  label: const Text(
                    'Play Sound! 🎵',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _isSoundPlayed ? "Now select what you heard" : "Play the sound first to enable choices",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _isSoundPlayed ? Colors.green : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.8,
                    ),
                    itemCount: _currentOptions.length,
                    itemBuilder: (context, index) {
                      final option = _currentOptions[index];
                      return Opacity(
                          opacity: _isSoundPlayed ? 1.0 : 0.5,
                          child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: option.color.withOpacity(0.4), width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: option.color.withOpacity(0.15),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            onTap: _isSoundPlayed ? () => _selectAnswer(option) : null,
                            borderRadius: BorderRadius.circular(20),
                            splashColor: option.color.withOpacity(0.2),
                            highlightColor: option.color.withOpacity(0.1),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(option.icon, size: 36, color: option.color),
                                  const SizedBox(height: 12),
                                  Text(
                                    option.label,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                        );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildElderlyUI() {
    final currentTest = _testSequence[_currentQuestionIndex];
    final int level = currentTest['level'] as int;
    final double amplitude = currentTest['amplitude'] as double;
    final int displayVol = (amplitude * 100).toInt();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Hearing Diagnosis', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.white,
        elevation: 1,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (_currentQuestionIndex + 1) / _totalQuestions,
                  backgroundColor: Colors.grey.shade300,
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
                  minHeight: 14,
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Level $level of 7 ✨  •  Question ${_currentQuestionIndex + 1} of $_totalQuestions',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.black),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black, width: 3),
                ),
                child: Column(
                  children: [
                    Container(
                      height: 48,
                      width: 56,
                      decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
                      child: const Icon(Icons.volume_up_rounded, size: 36, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Press the play button and select what you hear.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Volume: $displayVol%',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.black),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: _playSound,
                  icon: const Icon(Icons.play_arrow_rounded, size: 32),
                  label: const Text(
                    'PLAY SOUND',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 1),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _isSoundPlayed ? "Now select what you heard" : "Play the sound first to enable choices",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _isSoundPlayed ? Colors.green : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _isSoundPlayed ? "Now select what you heard" : "Play the sound first to enable choices",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _isSoundPlayed ? Colors.green : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 300,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 4.0,
                    ),
                    itemCount: _currentOptions.length,
                    itemBuilder: (context, index) {
                      final option = _currentOptions[index];
                      return Opacity(
                          opacity: _isSoundPlayed ? 1.0 : 0.5,
                          child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.black, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: _isSoundPlayed ? () => _selectAnswer(option) : null,
                            borderRadius: BorderRadius.circular(16),
                            splashColor: Colors.black12,
                            highlightColor: Colors.black12,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(option.icon, size: 32, color: option.color),
                                  const SizedBox(width: 16),
                                  Flexible(
                                    child: Text(
                                      option.label,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                        );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdultUI() {
    final currentTest = _testSequence[_currentQuestionIndex];
    final int level = currentTest['level'] as int;
    final double amplitude = currentTest['amplitude'] as double;
    final int displayVol = (amplitude * 100).toInt();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Adaptive Hearing Test', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / _totalQuestions,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Level $level of 7 ✨  •  Question ${_currentQuestionIndex + 1} of $_totalQuestions',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
              ),
              const SizedBox(height: 16),
              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.record_voice_over, size: 36, color: AppColors.primary),
                    const SizedBox(height: 16),
                    const Text(
                      'Listen to the spoken phrase.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Sound Intensity: $displayVol%',
                      style: const TextStyle(fontSize: 16, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: _playSound,
                  icon: const Icon(Icons.play_arrow_rounded, size: 24),
                  label: const Text(
                    'Play Sound',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _isSoundPlayed ? "Now select what you heard" : "Play the sound first to enable choices",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: _isSoundPlayed ? Colors.green : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.6,
                    ),
                    itemCount: _currentOptions.length,
                    itemBuilder: (context, index) {
                      final option = _currentOptions[index];
                      return Opacity(
                          opacity: _isSoundPlayed ? 1.0 : 0.5,
                          child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                          child: InkWell(
                            onTap: _isSoundPlayed ? () => _selectAnswer(option) : null,
                            borderRadius: BorderRadius.circular(16),
                            splashColor: AppColors.primary.withOpacity(0.1),
                            highlightColor: AppColors.primary.withOpacity(0.05),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(option.icon, size: 32, color: option.color),
                                  const SizedBox(height: 12),
                                  Text(
                                    option.label,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                        );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
