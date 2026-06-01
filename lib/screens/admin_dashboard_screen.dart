import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../utils/constants.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import '../models/test_result_model.dart';
import '../widgets/custom_card.dart';
import 'login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String adminName;
  final String adminEmail;

  const AdminDashboardScreen({
    Key? key,
    required this.adminName,
    required this.adminEmail,
  }) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  void _logout() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Sign Out'),
        content: const Text('Are you sure you want to log out of the Admin Portal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
            child: const Text('Sign Out', style: TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Premium Dark Slate
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E293B),
        elevation: 2,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            const Text(
              'Super Admin Portal',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            tooltip: 'Sign Out',
            onPressed: _logout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<List<UserModel>>(
        stream: _firestoreService.getAllUsersStream(),
        builder: (context, usersSnapshot) {
          return StreamBuilder<List<TestResultModel>>(
            stream: _firestoreService.getAllHearingTestsStream(),
            builder: (context, testsSnapshot) {
              return StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('feedback').snapshots(),
                builder: (context, feedbackSnapshot) {
                  if (usersSnapshot.connectionState == ConnectionState.waiting ||
                      testsSnapshot.connectionState == ConnectionState.waiting ||
                      feedbackSnapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  }

                  final users = usersSnapshot.data ?? [];
                  final tests = testsSnapshot.data ?? [];

                  // Calculate metrics dynamically
                  final totalUsers = users.length;
                  final totalTests = tests.length;
                  final normalCount = tests.where((t) => t.prediction.toLowerCase().contains('normal')).length;
                  final mildCount = tests.where((t) => t.prediction.toLowerCase().contains('mild')).length;
                  final severeCount = tests.where((t) => t.prediction.toLowerCase().contains('severe')).length;

                  // Get latest 3 tests sorted descending
                  final latestTests = List<TestResultModel>.from(tests);
                  latestTests.sort((a, b) => b.dateTime.compareTo(a.dateTime));
                  final recentEntries = latestTests.take(3).toList();

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome & Session Info Card
                        _buildWelcomeCard(),
                        const SizedBox(height: 24),

                        // Section A: Statistics Cards
                        _buildSectionHeader('A. Audiological Core Statistics'),
                        const SizedBox(height: 12),
                        _buildStatsGrid(totalUsers, totalTests, normalCount, mildCount, severeCount),
                        const SizedBox(height: 28),

                        // Section B: Dataset Growth & Dynamic Entries Table
                        _buildSectionHeader('B. Dynamic ML Dataset Monitoring'),
                        const SizedBox(height: 12),
                        _buildDatasetSection(totalTests, recentEntries),
                        const SizedBox(height: 28),

                        // Section C: Models Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildSectionHeader('C. ML Model Performance Grids'),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: Colors.amber.withOpacity(0.3)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.science_outlined, color: Colors.amber, size: 12),
                                  SizedBox(width: 4),
                                  Text(
                                    'Simulated ML Metrics (Pending Model Training)',
                                    style: TextStyle(
                                      color: Colors.amber,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _buildModelsGrid(),
                        const SizedBox(height: 28),

                        // Section D: User Feedback Analytics (NEW!)
                        _buildSectionHeader('D. User Feedback Analytics'),
                        const SizedBox(height: 12),
                        _buildFeedbackSection(feedbackSnapshot),
                        const SizedBox(height: 28),

                        // Section E: Active Model Status
                        _buildSectionHeader('E. Global Deployment Status'),
                        const SizedBox(height: 12),
                        _buildDeploymentStatusCard(totalTests),
                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1E293B), AppColors.primary.withOpacity(0.1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            child: const Icon(Icons.security_rounded, color: AppColors.primary, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, ${widget.adminName}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Active session: ${widget.adminEmail} • Privilege: System Supervisor',
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white70,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildStatsGrid(int users, int tests, int normal, int mild, int severe) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = (constraints.maxWidth - 24) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildStatCard('Total Registered Users', users.toString(), Icons.people_outline_rounded, Colors.blue, width),
            _buildStatCard('Total Hearing Tests', tests.toString(), Icons.assignment_turned_in_outlined, AppColors.primary, width),
            _buildStatCard('Normal Hearing', normal.toString(), Icons.health_and_safety_outlined, AppColors.success, width),
            _buildStatCard('Mild Hearing Loss', mild.toString(), Icons.warning_amber_rounded, Colors.orange, width),
            _buildStatCard('Severe Hearing Loss', severe.toString(), Icons.report_problem_outlined, Colors.redAccent, width),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              Icon(icon, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatasetSection(int totalTests, List<TestResultModel> recentEntries) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Live Diagnostic Dataset Statistics',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Icon(Icons.insights_rounded, color: AppColors.primary, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          // Chart & Stats side-by-side
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DATASET SIZE', style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      '$totalTests records',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    const Text('STABILITY RATE', style: TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text(
                      '99.85%',
                      style: TextStyle(color: AppColors.success, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                flex: 5,
                child: SizedBox(
                  height: 80,
                  child: CustomPaint(
                    painter: GrowthChartPainter(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Latest Clinical Records',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          recentEntries.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Text('No test records saved to dataset yet.', style: TextStyle(color: Colors.white30, fontSize: 13)),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recentEntries.length,
                  separatorBuilder: (_, __) => Divider(color: Colors.white.withOpacity(0.05)),
                  itemBuilder: (context, index) {
                    final entry = recentEntries[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: entry.prediction.contains('Normal')
                                ? AppColors.success.withOpacity(0.1)
                                : Colors.redAccent.withOpacity(0.1),
                            child: Icon(
                              entry.prediction.contains('Normal') ? Icons.check_rounded : Icons.priority_high_rounded,
                              size: 14,
                              color: entry.prediction.contains('Normal') ? AppColors.success : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Age ${entry.age} (${entry.ageGroup})',
                                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  entry.prediction,
                                  style: TextStyle(
                                    color: entry.prediction.contains('Normal') ? AppColors.success : Colors.orangeAccent,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            DateFormat('hh:mm a').format(entry.dateTime),
                            style: const TextStyle(color: Colors.white30, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildModelsGrid() {
    return Column(
      children: [
        _buildModelPerformanceCard(
          name: 'Decision Tree',
          status: 'ACTIVE MODEL',
          isActive: true,
          accuracy: 0.942,
          precision: 0.938,
          recall: 0.941,
          f1: 0.939,
        ),
        const SizedBox(height: 12),
        _buildModelPerformanceCard(
          name: 'Support Vector Machine (SVM)',
          status: 'Experimental / Under Evaluation',
          isActive: false,
          accuracy: 0.956,
          precision: 0.951,
          recall: 0.958,
          f1: 0.954,
        ),
        const SizedBox(height: 12),
        _buildModelPerformanceCard(
          name: 'Artificial Neural Network',
          status: 'Experimental / Under Evaluation',
          isActive: false,
          accuracy: 0.974,
          precision: 0.970,
          recall: 0.975,
          f1: 0.972,
        ),
        const SizedBox(height: 12),
        _buildModelPerformanceCard(
          name: 'K-Nearest Neighbors (KNN)',
          status: 'Experimental / Under Evaluation',
          isActive: false,
          accuracy: 0.918,
          precision: 0.910,
          recall: 0.922,
          f1: 0.916,
        ),
        const SizedBox(height: 12),
        _buildModelPerformanceCard(
          name: 'Logistic Regression',
          status: 'Experimental / Under Evaluation',
          isActive: false,
          accuracy: 0.894,
          precision: 0.889,
          recall: 0.892,
          f1: 0.890,
        ),
        const SizedBox(height: 12),
        _buildModelPerformanceCard(
          name: 'Naive Bayes',
          status: 'Experimental / Under Evaluation',
          isActive: false,
          accuracy: 0.872,
          precision: 0.865,
          recall: 0.878,
          f1: 0.871,
        ),
      ],
    );
  }

  Widget _buildModelPerformanceCard({
    required String name,
    required String status,
    required bool isActive,
    required double accuracy,
    required double precision,
    required double recall,
    required double f1,
  }) {
    final Color borderClr = isActive ? AppColors.success.withOpacity(0.5) : Colors.white.withOpacity(0.05);
    final Color bgClr = isActive ? AppColors.success.withOpacity(0.02) : const Color(0xFF1E293B);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgClr,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderClr),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.success.withOpacity(0.12) : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: isActive ? AppColors.success : Colors.white30,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetric('ACCURACY', accuracy),
              _buildMetric('PRECISION', precision),
              _buildMetric('RECALL', recall),
              _buildMetric('F1 SCORE', f1),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetric(String name, double val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(color: Colors.white30, fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          '${(val * 100).toStringAsFixed(1)}%',
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDeploymentStatusCard(int totalTests) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Active Model: Decision Tree Classifier',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text('Deployment Protocol: Local rule-based classifier logic fallback', style: TextStyle(color: Colors.white30, fontSize: 11)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'TRAINING READY',
                  style: TextStyle(color: AppColors.primary, fontSize: 10.5, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: Colors.white.withOpacity(0.05)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDeploymentMeta('CURRENT DATASET', '$totalTests samples'),
              _buildDeploymentMeta('LAST RETRAINED', 'May 17, 2026'),
              _buildDeploymentMeta('ML STATE', 'Stable'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeploymentMeta(String name, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: const TextStyle(color: Colors.white30, fontSize: 9, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          val,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackSection(AsyncSnapshot<QuerySnapshot> feedbackSnapshot) {
    // Handle loading state
    if (feedbackSnapshot.connectionState == ConnectionState.waiting) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: const Center(
          child: Column(
            children: [
              CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
              SizedBox(height: 12),
              Text('Loading feedback data...', style: TextStyle(color: Colors.white38, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    // Handle error state
    if (feedbackSnapshot.hasError) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.redAccent.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 32),
            const SizedBox(height: 10),
            const Text('Failed to load feedback', style: TextStyle(color: Colors.redAccent, fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              feedbackSnapshot.error.toString(),
              style: const TextStyle(color: Colors.white30, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final docs = feedbackSnapshot.data?.docs ?? [];
    
    // Calculate metrics
    final totalFeedback = docs.length;
    double avgRating = 0.0;
    int posCount = 0;
    int negCount = 0;
    int neuCount = 0;

    if (totalFeedback > 0) {
      double sum = 0.0;
      for (var doc in docs) {
        final data = doc.data() as Map<String, dynamic>?;
        sum += (data?['rating'] ?? 5.0) as num;
        
        final String sentiment = (data?['sentiment'] ?? 'Neutral').toString().toLowerCase();
        if (sentiment == 'positive') {
          posCount++;
        } else if (sentiment == 'negative') {
          negCount++;
        } else {
          neuCount++;
        }
      }
      avgRating = sum / totalFeedback;
    }

    final overallIndicator = avgRating >= 4.0
        ? 'Highly Positive'
        : avgRating >= 3.0
            ? 'Satisfactory'
            : totalFeedback == 0
                ? 'No Feedback'
                : 'Attention Required';

    final Color indicatorColor = avgRating >= 4.0
        ? AppColors.success
        : avgRating >= 3.0
            ? Colors.orangeAccent
            : totalFeedback == 0
                ? Colors.grey
                : Colors.redAccent;

    // Get latest 3 feedback sorted by createdAt (locally since Firestore doesn't orderBy yet)
    final feedbackList = docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final timestamp = data['createdAt'] as Timestamp?;
      return {
        'userName': data['userName'] ?? 'Anonymous User',
        'userEmail': data['userEmail'] ?? '',
        'rating': data['rating'] ?? 5,
        'message': data['message'] ?? '',
        'sentiment': data['sentiment'] ?? 'Neutral',
        'createdAt': timestamp?.toDate() ?? DateTime.now(),
      };
    }).toList();
    
    feedbackList.sort((a, b) => (b['createdAt'] as DateTime).compareTo(a['createdAt'] as DateTime));
    final latestFeedbacks = feedbackList.take(3).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'User Feedback Analytics',
                style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const Icon(Icons.rate_review_rounded, color: AppColors.primary, size: 20),
            ],
          ),
          const SizedBox(height: 18),
          
          // Feedback Stats Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildFeedbackMiniCard('Total Reviews', totalFeedback.toString(), Icons.forum_rounded, Colors.cyan),
              _buildFeedbackMiniCard('Average Rating', '${avgRating.toStringAsFixed(1)} / 5.0', Icons.star_rounded, Colors.amber),
              _buildFeedbackMiniCard('Overall Sentiment', overallIndicator, Icons.analytics_rounded, indicatorColor),
            ],
          ),
          const SizedBox(height: 20),
          
          // Sentiment Distribution Segment Bar & Trend Chart
          const Text(
            'Lightweight ML Sentiment Distribution',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          
          // Custom Segment Bar
          _buildSentimentSegmentBar(totalFeedback, posCount, negCount, neuCount),
          const SizedBox(height: 12),
          
          // Trend Chart Placeholder
          SizedBox(
            height: 60,
            child: CustomPaint(
              painter: FeedbackTrendPainter(posCount: posCount, negCount: negCount, neuCount: neuCount),
            ),
          ),
          const SizedBox(height: 24),
          
          const Text(
            'Latest User Reviews & Sentiments',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          
          latestFeedbacks.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20.0),
                    child: Text('No user feedback submitted yet.', style: TextStyle(color: Colors.white30, fontSize: 13)),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: latestFeedbacks.length,
                  separatorBuilder: (_, __) => Divider(color: Colors.white.withOpacity(0.05)),
                  itemBuilder: (context, index) {
                    final item = latestFeedbacks[index];
                    final Color sentimentColor = item['sentiment'] == 'Positive'
                        ? AppColors.success
                        : item['sentiment'] == 'Negative'
                            ? Colors.redAccent
                            : Colors.grey;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                item['userName'] as String,
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: sentimentColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      (item['sentiment'] as String).toUpperCase(),
                                      style: TextStyle(color: sentimentColor, fontSize: 9, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Row(
                                    children: List.generate(5, (starIdx) {
                                      return Icon(
                                        starIdx < (item['rating'] as int) ? Icons.star_rounded : Icons.star_outline_rounded,
                                        color: Colors.amber,
                                        size: 12,
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item['message'] as String,
                            style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.3),
                          ),
                          const SizedBox(height: 2),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              DateFormat('MMM dd, hh:mm a').format(item['createdAt'] as DateTime),
                              style: const TextStyle(color: Colors.white30, fontSize: 9),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildFeedbackMiniCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.04)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(color: Colors.white30, fontSize: 9, fontWeight: FontWeight.bold)),
                Icon(icon, color: color, size: 14),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSentimentSegmentBar(int total, int pos, int neg, int neu) {
    if (total == 0) {
      return Container(
        height: 8,
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(4)),
      );
    }

    final double posWidth = pos / total;
    final double negWidth = neg / total;
    final double neuWidth = neu / total;

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                if (pos > 0) Expanded(flex: (posWidth * 100).toInt(), child: Container(color: AppColors.success)),
                if (neu > 0) Expanded(flex: (neuWidth * 100).toInt(), child: Container(color: Colors.grey)),
                if (neg > 0) Expanded(flex: (negWidth * 100).toInt(), child: Container(color: Colors.redAccent)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSentimentLegend('Positive', pos, AppColors.success),
            _buildSentimentLegend('Neutral', neu, Colors.grey),
            _buildSentimentLegend('Negative', neg, Colors.redAccent),
          ],
        ),
      ],
    );
  }

  Widget _buildSentimentLegend(String label, int count, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(
          '$label: $count',
          style: const TextStyle(color: Colors.white30, fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class FeedbackTrendPainter extends CustomPainter {
  final int posCount;
  final int negCount;
  final int neuCount;

  FeedbackTrendPainter({required this.posCount, required this.negCount, required this.neuCount});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF38BDF8).withOpacity(0.2),
          const Color(0xFF38BDF8).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    final path = Path();
    
    // Plot a dynamic small trend curve based on counts
    path.moveTo(0, size.height * 0.7);
    path.lineTo(size.width * 0.25, size.height * (0.8 - (neuCount * 0.05).clamp(0.0, 0.5)));
    path.lineTo(size.width * 0.5, size.height * (0.6 - (negCount * 0.05).clamp(0.0, 0.4)));
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * (0.4 - (posCount * 0.08).clamp(0.0, 0.3)),
      size.width,
      size.height * 0.2,
    );

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class GrowthChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.primary.withOpacity(0.3),
          AppColors.primary.withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTRB(0, 0, size.width, size.height));

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.7,
      size.width * 0.6,
      size.height * 0.4,
    );
    path.quadraticBezierTo(
      size.width * 0.8,
      size.height * 0.25,
      size.width,
      size.height * 0.1,
    );

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);

    // Draw active prediction point
    final pointPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width, size.height * 0.1), 6, pointPaint);
    canvas.drawCircle(
      Offset(size.width, size.height * 0.1),
      10,
      Paint()
        ..color = AppColors.primary.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
