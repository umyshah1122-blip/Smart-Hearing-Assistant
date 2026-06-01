import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../utils/constants.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/custom_card.dart';
import 'test_instruction_screen.dart';
import 'history_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'age_input_screen.dart';

class HomeScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeScreen({
    Key? key,
    this.userName = 'Sara Khan',
    this.userEmail = 'sara.khan@gmail.com',
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  void _onNavTap(int index) {
    if (index == _currentIndex) return;
    
    Widget nextScreen;
    switch (index) {
      case 1:
        nextScreen = const HistoryScreen();
        break;
      case 2:
        nextScreen = const AgeInputScreen();
        break;
      case 3:
        nextScreen = const MapScreen();
        break;
      case 4:
        nextScreen = ProfileScreen(
          userName: widget.userName,
          userEmail: widget.userEmail,
        );
        break;
      default:
        nextScreen = HomeScreen(
          userName: widget.userName,
          userEmail: widget.userEmail,
        );
    }

    if (index != 0) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => nextScreen),
      );
    }
  }

  void _showNotificationsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.notifications_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Notifications'),
          ],
        ),
        content: const Text(
          'No updates available right now.',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showFeedbackDialog() {
    int selectedRating = 5;
    final messageController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(
              children: [
                Icon(Icons.rate_review_rounded, color: AppColors.primary),
                SizedBox(width: 8),
                Text('Share Your Feedback'),
              ],
            ),
            content: isSaving
                ? const SizedBox(
                    height: 150,
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'How would you rate your experience?',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final starRating = index + 1;
                            return IconButton(
                              icon: Icon(
                                starRating <= selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                                color: Colors.amber,
                                size: 32,
                              ),
                              onPressed: () {
                                setDialogState(() {
                                  selectedRating = starRating;
                                });
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Your Message',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: messageController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: 'Enter your comments or suggestions here...',
                            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
            actions: isSaving
                ? []
                : [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () async {
                        final msg = messageController.text.trim();
                        if (msg.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please enter a feedback message.')),
                          );
                          return;
                        }

                        // Lightweight ML-style sentiment analysis logic
                        String sentiment = 'Neutral';
                        final lowerMsg = msg.toLowerCase();
                        if (lowerMsg.contains('good') ||
                            lowerMsg.contains('great') ||
                            lowerMsg.contains('helpful') ||
                            lowerMsg.contains('excellent')) {
                          sentiment = 'Positive';
                        } else if (lowerMsg.contains('bad') ||
                            lowerMsg.contains('issue') ||
                            lowerMsg.contains('poor') ||
                            lowerMsg.contains('problem')) {
                          sentiment = 'Negative';
                        }

                        setDialogState(() => isSaving = true);
                        try {
                          final user = FirebaseAuth.instance.currentUser;
                          final String uid = user?.uid ?? 'anonymous';
                          
                          await FirebaseFirestore.instance.collection('feedback').add({
                            'uid': uid,
                            'userName': widget.userName,
                            'userEmail': widget.userEmail,
                            'rating': selectedRating,
                            'message': msg,
                            'sentiment': sentiment,
                            'createdAt': FieldValue.serverTimestamp(),
                          });

                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Thank you! Your feedback has been saved.'),
                                backgroundColor: AppColors.success,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => isSaving = false);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to save feedback: $e'),
                                backgroundColor: AppColors.accent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${widget.userName.split(' ').first}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Your hearing health is our priority',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: _showNotificationsDialog,
                        icon: const Icon(Icons.notifications_active_outlined, color: AppColors.primary, size: 24),
                        tooltip: 'Notifications',
                      ),
                      IconButton(
                        onPressed: _showFeedbackDialog,
                        icon: const Icon(Icons.rate_review_outlined, color: AppColors.primary, size: 24),
                        tooltip: 'Submit Feedback',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              CustomCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.graphic_eq, color: AppColors.primary),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Quick Hearing Scan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Test your hearing capability across different frequencies using our smart hardware.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => _onNavTap(2),
                        child: const Text('Run Diagnosis', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomCard(
                      onTap: () => _onNavTap(1),
                      padding: const EdgeInsets.all(16),
                      child: const Column(
                        children: [
                          Icon(Icons.history, color: AppColors.primary, size: 32),
                          SizedBox(height: 12),
                          Text('History', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomCard(
                      onTap: () => _onNavTap(3),
                      padding: const EdgeInsets.all(16),
                      child: const Column(
                        children: [
                          Icon(Icons.local_hospital, color: AppColors.primary, size: 32),
                          SizedBox(height: 12),
                          Text('Find Clinic', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
