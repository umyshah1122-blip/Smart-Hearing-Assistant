import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/test_result_model.dart';
import '../utils/constants.dart';
import 'custom_card.dart';

class HistoryCard extends StatelessWidget {
  final TestResultModel result;
  
  const HistoryCard({Key? key, required this.result}) : super(key: key);

  Widget _buildMetadataBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    if (result.prediction.contains("Normal")) {
      statusColor = AppColors.success;
    } else if (result.prediction.contains("Mild")) {
      statusColor = Colors.orange;
    } else {
      statusColor = Colors.redAccent;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: CustomCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    result.prediction,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  DateFormat('MMM dd, yyyy • hh:mm a').format(result.dateTime),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildMetadataBadge(Icons.assignment_turned_in_outlined, 'Test: ${result.testType == 'adaptive_sound_recognition' ? 'Adaptive Sound' : 'Frequency'}'),
                _buildMetadataBadge(Icons.score_outlined, 'Score: ${result.correctAnswers}/${result.totalQuestions}'),
                _buildMetadataBadge(Icons.leaderboard_outlined, 'Highest Lvl: ${result.highestLevelPassed}'),
                _buildMetadataBadge(Icons.person_outline_rounded, 'Age: ${result.age}'),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 20, color: statusColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      result.recommendation,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
