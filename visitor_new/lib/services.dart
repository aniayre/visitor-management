import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';


class Services {
  // ================= BASE URLS =================
  final String nodeBase = 'http://192.168.0.101:3000/api'; // Node backend
  final String pythonBase = 'http://192.168.0.101:5000'; // Python backend

  // ================== AUTH ==================
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Authorization': token != null ? 'Bearer $token' : '',
    };
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final uri = Uri.parse('$nodeBase/auth/login');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"identifier": identifier, "password": password}));
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      if (data['token'] != null) {
        await saveToken(data['token']);
      }
      if (data['user'] != null) {
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('user', jsonEncode(data['user']));
        prefs.setString('userId', data['user']['id'].toString());
      }
      return data;
    } else {
      throw Exception('Login failed: ${res.body}');
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> payload) async {
    final uri = Uri.parse('$nodeBase/auth/register');

    try {
      final res = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      final data = jsonDecode(res.body);

      if (res.statusCode == 201 || res.statusCode == 200) {
        // Successful registration
        return {
          "success": true,
          "message": data['message'] ?? "Registration successful",
          "userId": data['userId'], // optional
        };
      } else {
        // Backend returned an error
        return {
          "success": false,
          "message": data['message'] ?? "Registration failed",
        };
      }
    } catch (e) {
      // Network or parsing error
      return {
        "success": false,
        "message": "Registration failed: $e",
      };
    }
  }


  Future<Map<String, dynamic>> getProfile() async {
    final uri = Uri.parse('$nodeBase/auth/profile');
    final headers = await getAuthHeaders();

    final res = await http.get(uri, headers: headers);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Profile fetch failed: ${res.body}');
    }
  }


  Future<Map<String, dynamic>> updateProfile(
      Map<String, dynamic> payload) async {
    final uri = Uri.parse('$nodeBase/auth/profile');
    final res = await http.put(uri,
        headers: await getAuthHeaders(), body: jsonEncode(payload));
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Profile update failed: ${res.body}');
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final uri = Uri.parse('$nodeBase/auth/profile/password');
    final res = await http.put(uri,
        headers: await getAuthHeaders(),
        body: jsonEncode({
          "currentPassword": currentPassword,
          "newPassword": newPassword,
        }));
    if (res.statusCode != 200) {
      throw Exception('Password change failed: ${res.body}');
    }
  }

  // ================== VISITOR (Node APIs) ==================
  Future<List<dynamic>> getCurrentVisitors() async {
    final uri = Uri.parse('$nodeBase/visitor/current');
    final res = await http.get(uri, headers: await getAuthHeaders());
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load visitors: ${res.body}');
    }
  }

  Future<void> markVisitorExit(int transactionId) async {
    final uri = Uri.parse('$nodeBase/visitor/$transactionId/exit');
    final res = await http.put(uri, headers: await getAuthHeaders());
    if (res.statusCode != 200) {
      throw Exception('Failed to mark exit: ${res.body}');
    }
  }


  Future<Map<String, dynamic>> markVisitorRevisit(
      Map<String, dynamic> payload) async {
    final uri = Uri.parse('$nodeBase/visitor/revisit');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload));
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Revisit failed: ${res.body}');
    }
  }

  Future<Map<String, dynamic>> getVisitHistory(int visitorId) async {
    final uri = Uri.parse('$nodeBase/visitor/history/$visitorId');
    final res = await http.get(uri, headers: await getAuthHeaders());
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load history: ${res.body}');
    }
  }

  Future<Map<String, dynamic>> getStats() async {
    final uri = Uri.parse('$nodeBase/visitor/stats');
    final res = await http.get(uri, headers: await getAuthHeaders());
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('Failed to load stats: ${res.body}');
    }
  }

  Future<Map<String, dynamic>?> getVisitorByQR(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$nodeBase/visitor/by-qr/$token'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']; // <--- match backend response
      } else {
        return null;
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching visitor by QR: $e');
      return null;
    }
  }

  // ================== DROPDOWN (Node APIs) ==================
  Future<List<Map<String, dynamic>>> getEmployees() async {
    final uri = Uri.parse('$nodeBase/masemp');
    final res = await http.get(uri, headers: await getAuthHeaders());
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    } else {
      throw Exception('Failed to load employees: ${res.body}');
    }
  }

  Future<List<Map<String, dynamic>>> getPurposes() async {
    final uri = Uri.parse('$nodeBase/maspurpose');
    final res = await http.get(uri, headers: await getAuthHeaders());
    if (res.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    } else {
      throw Exception('Failed to load purposes: ${res.body}');
    }
  }



  // ================== PYTHON BACKEND ==================
  // OCR: Extract ID details
  Future<Map<String, dynamic>> extractIdDetails(File file) async {
    final uri = Uri.parse('$pythonBase/process-id');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('id_image', file.path));
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    } else {
      throw Exception('ID OCR failed: ${res.body}');
    }
  }

  Future<bool> submitVisitor({
    required String name,
    required String gender,
    required String phone,
    required String email,
    required int empId,
    required int purposeId,
    required File visitorPhoto,
    File? idPhoto,
    List<String>? guests,
    String? vehicleNumber,
    String? driverName,
    File? vehiclePhoto,
    required String qrToken,
  }) async {
    final uri = Uri.parse('$nodeBase/visitor/add');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll(await getAuthHeaders());

    request.fields['name'] = name;
    request.fields['gender'] = gender;
    request.fields['phone'] = phone;
    request.fields['email'] = email;
    request.fields['empid'] = empId.toString();
    request.fields['purposeid'] = purposeId.toString();
    request.fields['qrToken'] = qrToken;

    if (guests != null && guests.isNotEmpty) {
      request.fields['guests'] = jsonEncode(guests);
    }

    if (vehicleNumber != null) request.fields['vehicleNumber'] = vehicleNumber;
    if (driverName != null) request.fields['driverName'] = driverName;
    if (vehiclePhoto != null) {
      request.files.add(await http.MultipartFile.fromPath('vehiclePhoto', vehiclePhoto.path));
    }

    request.files.add(await http.MultipartFile.fromPath('visitorPhoto', visitorPhoto.path));
    if (idPhoto != null) {
      request.files.add(await http.MultipartFile.fromPath('id_photo_path', idPhoto.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    debugPrint("Submit response: ${response.statusCode} ${response.body}");
    return response.statusCode == 200;
  }

  Future<bool> saveHelmetToServer(String id, String color) async {
    try {
      final url = Uri.parse("$nodeBase/helmet/add"); //  remove extra `/api` if already in nodeBase
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"helmet_id": id, "color": color}),
      );

      debugPrint("Helmet save response: ${response.statusCode} ${response.body}");

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("❌ Error saving helmet: $e");
      return false;
    }
  }

  Future<bool> deleteHelmet(String helmetId) async {
    try {
      final url = Uri.parse("$nodeBase/helmet/$helmetId");
      final response = await http.delete(url);

      debugPrint("Delete response: ${response.statusCode} ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("❌ Error deleting helmet: $e");
      return false;
    }
  }
  /// Fetch helmets from backend
  Future<List<Map<String, dynamic>>> fetchHelmets() async {
    try {
      final url = Uri.parse("$nodeBase/helmet/current");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      print("❌ Error fetching helmets: $e");
      return [];
    }
  }




  // Assign helmet
  Future<bool> assignHelmet(int transactionId, String helmetId) async {
    final response = await http.post(
      Uri.parse("$nodeBase/helmet/assign"),  // ✅ Hits Node.js route
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "transactionId": transactionId,
        "helmetId": helmetId,
      }),
    );

    return response.statusCode == 200;
  }

  // Collect helmet
  Future<bool> collectHelmet(int transactionId) async {
    final response = await http.post(
      Uri.parse("$nodeBase/helmet/collect"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "transactionId": transactionId,
      }),
    );

    debugPrint("Collect helmet response: ${response.body}");

    return response.statusCode == 200;
  }

  //outward vehicle detail store to the DB
  Future<Map<String, dynamic>> addVehicle(Map<String, dynamic> data) async {
    final uri = Uri.parse('$nodeBase/vehicles/add-vehicle');
    final request = http.MultipartRequest('POST', uri);

    for (var entry in data.entries) {
      final key = entry.key;
      final value = entry.value;

      if (value is String) {
        request.fields[key] = value;
      } else if (value != null) {
        final file = await http.MultipartFile.fromPath(key, value.path);
        request.files.add(file);
      }
    }

    final response = await request.send();
    final resBody = await response.stream.bytesToString();
    return jsonDecode(resBody);
  }
// ---------------- Get all vehicles ----------------
  Future<List> getVehicles() async {
    try {
      final res = await http.get(Uri.parse("$nodeBase/vehicles/get-vehicle"));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (data["success"] == true) {
          return data["vehicles"];
        }
      }
      return [];
    } catch (e) {
      print("Error fetching vehicles: $e");
      return [];
    }
  }

  // ---------------- Mark vehicle exit ----------------
  Future<bool> markVehicleExit(int vehicleId) async {
    try {
      final res = await http.put(
        Uri.parse("$nodeBase/vehicles/$vehicleId/exit"),
      );
      if (res.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      print("Error marking exit: $e");
      return false;
    }
  }

}

