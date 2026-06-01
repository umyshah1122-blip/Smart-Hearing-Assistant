import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HardwareService {
  static const String _ipKey = 'esp32_ip';
  
  // Save ESP32 IP
  Future<void> saveESP32IP(String ip) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ipKey, ip);
  }

  // Get ESP32 IP
  Future<String?> getESP32IP() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_ipKey);
  }

  // Play frequency
  Future<bool> playFrequency(int freq) async {
    try {
      String? ip = await getESP32IP();
      if (ip == null || ip.isEmpty) {
        print("ESP32 IP not set");
        return false; // Cannot play
      }

      // e.g. http://192.168.1.100/play?freq=20000
      final url = Uri.parse('http://$ip/play?freq=$freq');
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        return true;
      } else {
        print("Hardware returned status: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Error playing frequency: $e");
      return false; // Hardware offline or timeout
    }
  }
}
