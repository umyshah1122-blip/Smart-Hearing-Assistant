import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/hearing_response_model.dart';
import '../utils/constants.dart';

class MLApiService {
  
  Future<Map<String, dynamic>> predictHearing(int age, List<HearingResponse> responses) async {
    // Attempt API Call
    try {
      final url = Uri.parse(AppConstants.mlApiUrl);
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'age': age,
          'responses': responses.map((r) => r.toMap()).toList(),
        }),
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("API Error");
      }
    } catch (e) {
      print("ML API Offline or Failed. Using fallback. Error: $e");
      return _fallbackPrediction(responses);
    }
  }

  // Rule-based fallback if ML API is offline
  Map<String, dynamic> _fallbackPrediction(List<HearingResponse> responses) {
    int totalHeard = responses.where((r) => r.heard == 1).length;
    int totalFreq = responses.length;
    
    // Sort descending by frequency to check high frequencies
    var sorted = List<HearingResponse>.from(responses);
    sorted.sort((a, b) => b.frequency.compareTo(a.frequency));
    
    bool missedHigh = false;
    if (sorted.isNotEmpty && sorted.first.heard == 0) {
      missedHigh = true; // Missed the highest frequency
    }

    String prediction;
    double confidence;
    String recommendation;

    if (totalHeard == totalFreq) {
      prediction = "Normal Hearing";
      confidence = 0.95;
      recommendation = "Your hearing appears to be normal. Continue protecting your ears from loud noises.";
    } else if (totalHeard >= totalFreq - 2 && missedHigh) {
      prediction = "Mild Hearing Loss";
      confidence = 0.85;
      recommendation = "You may have slight difficulty with high-pitched sounds. Consider consulting an audiologist if you notice issues.";
    } else if (totalHeard > totalFreq / 2) {
      prediction = "Mild Hearing Loss";
      confidence = 0.82;
      recommendation = "You seem to miss some frequencies. It is recommended to consult an ENT specialist.";
    } else {
      prediction = "Severe Hearing Loss";
      confidence = 0.90;
      recommendation = "You missed many frequencies. Please consult an ENT specialist for a comprehensive medical diagnosis.";
    }

    return {
      "prediction": prediction,
      "confidence": confidence,
      "recommendation": recommendation,
    };
  }
}
