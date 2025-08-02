import 'package:shared_preferences/shared_preferences.dart';

class PrefsService {
  // Key to store the employee ID
  static const String _employeeIdKey = 'employeeId';

  // Save the employee ID
  static Future<void> saveEmployeeId(String employeeId) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(_employeeIdKey, employeeId);
  }

  // Get the employee ID
  static Future<String?> getEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_employeeIdKey);
  }

  // Remove the employee ID
  static Future<void> removeEmployeeId() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove(_employeeIdKey);
  }
}
