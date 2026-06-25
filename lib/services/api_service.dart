import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';
import 'auth_service.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final response = await http.post(
      Uri.parse(AppConstants.loginUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'userName': username, 'password': password}),
    );
    return json.decode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getEmployeeStats(String empId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('${AppConstants.employeePortalUrl}/$empId'),
      headers: headers,
    );
    return json.decode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getAttendance(
      {int pageNumber = 1, int pageSize = 50}) async {
    final headers = await _getHeaders();
    final empId = await AuthService.getEmpId();
    final url =
        '${AppConstants.attendanceUrl}?pageNumber=$pageNumber&pageSize=$pageSize';
    final response = await http.get(Uri.parse(url), headers: headers);
    final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
    if (jsonResponse['sucess'] == true && jsonResponse['data'] != null) {
      final all = jsonResponse['data'] as List;
      jsonResponse['data'] = all
          .where((item) =>
              item['empId']?.toString().toLowerCase() ==
              empId?.toLowerCase())
          .toList();
    }
    return jsonResponse;
  }

  static Future<Map<String, dynamic>> getLeaves(
      {int pageNumber = 1, int pageSize = 50}) async {
    final headers = await _getHeaders();
    final empId = await AuthService.getEmpId();
    final url =
        '${AppConstants.leavesUrl}?pageNumber=$pageNumber&pageSize=$pageSize';
    final response = await http.get(Uri.parse(url), headers: headers);
    final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
    if (jsonResponse['sucess'] == true && jsonResponse['data'] != null) {
      final all = jsonResponse['data'] as List;
      jsonResponse['data'] = all
          .where((item) =>
              item['empId']?.toString().toLowerCase() ==
              empId?.toLowerCase())
          .toList();
    }
    return jsonResponse;
  }

  static Future<Map<String, dynamic>> getSalaries(
      {int pageNumber = 1, int pageSize = 20}) async {
    final headers = await _getHeaders();
    final empId = await AuthService.getEmpId();
    final url =
        '${AppConstants.salaryUrl}?empId=$empId&pageNumber=$pageNumber&pageSize=$pageSize';
    final response = await http.get(Uri.parse(url), headers: headers);
    return json.decode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> punchIn() async {
    final headers = await _getHeaders();
    final empId = await AuthService.getEmpId();
    final now = DateTime.now();
    
    // Status: late if check in is after 9:30 AM
    String status = 'Present';
    if (now.hour > 9 || (now.hour == 9 && now.minute > 30)) {
      status = 'Late';
    }

    final body = {
      'id': _generateUUID(),
      'empId': empId,
      'date': now.toIso8601String(),
      'checkInTime': now.toIso8601String(),
      'checkOutTime': null,
      'status': status,
      'role': 'Employee',
      'isActive': true,
    };

    final response = await http.post(
      Uri.parse(AppConstants.attendanceUrl),
      headers: headers,
      body: json.encode(body),
    );
    return json.decode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> punchOut(Map<String, dynamic> todayAttendance) async {
    final headers = await _getHeaders();
    final now = DateTime.now();

    final body = {
      ...todayAttendance,
      'checkOutTime': now.toIso8601String(),
      'onUpdate': now.toIso8601String(),
    };

    final response = await http.put(
      Uri.parse(AppConstants.attendanceUrl),
      headers: headers,
      body: json.encode(body),
    );
    return json.decode(response.body) as Map<String, dynamic>;
  }

  static String _generateUUID() {
    final random = Random.secure();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    values[6] = (values[6] & 0x0f) | 0x40; // version 4
    values[8] = (values[8] & 0x3f) | 0x80; // variant
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) buffer.write('-');
      buffer.write(values[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
