import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/study_model.dart';
import '../model/user_model.dart';

class DatabaseHelper {
  static const String _baseUrl = "http://localhost/share_study";
  //static const String _baseUrl = "http://10.0.2.2/share_study";

  // Fungsi untuk menyimpan study dengan gambar (support web & mobile)
  static Future<bool> insertStudy(StudyModel study, dynamic imageFile) async {
    final url = Uri.parse("$_baseUrl/add_study.php");

    try {
      var request = http.MultipartRequest('POST', url);

      // Tambahkan data study
      request.fields['user_id'] = study.userId.toString();
      request.fields['title'] = study.title;
      request.fields['summary'] = study.summary;
      request.fields['important_points'] = study.importantPoints;
      request.fields['description'] = study.description;
      request.fields['notes'] = study.notes;

      // Handle gambar berdasarkan platform
      if (imageFile != null) {
        if (kIsWeb && imageFile is Uint8List) {
          // Untuk web platform
          var multipartFile = http.MultipartFile.fromBytes(
            'image',
            imageFile,
            filename:
                'study_image_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
          request.files.add(multipartFile);
        } else if (!kIsWeb && imageFile is File) {
          // Untuk mobile platform
          var multipartFile = await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          );
          request.files.add(multipartFile);
        }
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      print("Response Status: ${response.statusCode}");
      print("Response Data: $responseData");

      if (response.statusCode == 200) {
        final result = json.decode(responseData);
        return result['success'] == true;
      } else {
        print("HTTP Error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Insert Study Error: $e");
      return false;
    }
  }

  // Fungsi untuk mengambil semua study berdasarkan user
  static Future<List<StudyModel>> getStudiesByUser(String userId) async {
    final url = Uri.parse("$_baseUrl/get_studies2.php?user_id=$userId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['success'] == true) {
          List<StudyModel> studies = [];
          for (var item in result['data']) {
            studies.add(StudyModel.fromJson(item));
          }
          return studies;
        }
      }
      return [];
    } catch (e) {
      print("Get Studies Error: $e");
      return [];
    }
  }

  // Fungsi untuk mengambil semua study (untuk admin)
  static Future<List<StudyModel>> getAllStudies() async {
    final url = Uri.parse("$_baseUrl/get_all_studies.php");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['success'] == true) {
          List<StudyModel> studies = [];
          for (var item in result['data']) {
            studies.add(StudyModel.fromJson(item));
          }
          return studies;
        }
      }
      return [];
    } catch (e) {
      print("Get All Studies Error: $e");
      return [];
    }
  }

  // Update fungsi deleteStudy di database_helper.dart
  static Future<bool> deleteStudy(int studyId) async {
    final url = Uri.parse("$_baseUrl/delete_study.php");

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'study_id': studyId.toString()},
      );

      print("Delete Response Status: ${response.statusCode}");
      print("Delete Response Body: ${response.body}");

      if (response.statusCode == 200) {
        try {
          final result = json.decode(response.body);
          return result['success'] == true;
        } catch (e) {
          print("JSON Decode Error: $e");
          print("Raw Response: ${response.body}");
          return false;
        }
      } else {
        print("HTTP Error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Delete Study Error: $e");
      return false;
    }
  }

  // Update fungsi getStudyById di database_helper.dart
  static Future<StudyModel?> getStudyById(int studyId) async {
    final url = Uri.parse("$_baseUrl/get_study_detail.php?study_id=$studyId");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['success'] == true && result['data'] != null) {
          return StudyModel.fromJson(result['data']);
        }
      }
      return null;
    } catch (e) {
      print("Get Study Detail Error: $e");
      return null;
    }
  }

  // Fungsi untuk update study dengan gambar (support web & mobile)
  static Future<bool> updateStudy(StudyModel study, dynamic imageFile) async {
    final url = Uri.parse("$_baseUrl/update_study.php");

    try {
      var request = http.MultipartRequest('POST', url);

      // Tambahkan data study
      request.fields['study_id'] = study.studyId.toString();
      request.fields['user_id'] = study.userId.toString();
      request.fields['title'] = study.title;
      request.fields['summary'] = study.summary;
      request.fields['important_points'] = study.importantPoints;
      request.fields['description'] = study.description;
      request.fields['notes'] = study.notes;

      // Handle gambar berdasarkan platform (jika ada)
      if (imageFile != null) {
        if (kIsWeb && imageFile is Uint8List) {
          // Untuk web platform
          var multipartFile = http.MultipartFile.fromBytes(
            'image',
            imageFile,
            filename:
                'study_image_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
          request.files.add(multipartFile);
        } else if (!kIsWeb && imageFile is File) {
          // Untuk mobile platform
          var multipartFile = await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          );
          request.files.add(multipartFile);
        }
      }

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      print("Update Response Status: ${response.statusCode}");
      print("Update Response Data: $responseData");

      if (response.statusCode == 200) {
        final result = json.decode(responseData);
        return result['success'] == true;
      } else {
        print("HTTP Error: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("Update Study Error: $e");
      return false;
    }
  }

  // Fungsi untuk menghitung total users
  static Future<int> getTotalUsers() async {
    final url = Uri.parse("$_baseUrl/get_total_users.php");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['success'] == true) {
          return result['total'] ?? 0;
        }
      }
      return 0;
    } catch (e) {
      print("Get Total Users Error: $e");
      return 0;
    }
  }

  // Fungsi untuk menghitung total studies
  static Future<int> getTotalStudies() async {
    final url = Uri.parse("$_baseUrl/get_total_studies.php");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final result = json.decode(response.body);
        if (result['success'] == true) {
          return result['total'] ?? 0;
        }
      }
      return 0;
    } catch (e) {
      print("Get Total Studies Error: $e");
      return 0;
    }
  }

  // Get all users
  static Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/get_users.php'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          List<UserModel> users = [];
          for (var user in data['data']) {
            users.add(UserModel.fromJson(user));
          }
          return users;
        } else {
          throw Exception(data['message']);
        }
      } else {
        throw Exception('Failed to load users');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Delete user
  static Future<bool> deleteUser(int userId) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/delete_user.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      } else {
        throw Exception('Failed to delete user');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // Update user status
  static Future<bool> updateUserStatus(int userId, String status) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/update_user_status.php'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'user_id': userId, 'status': status}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      } else {
        throw Exception('Failed to update user status');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<List<StudyModel>> getAllStudiesForStatistics() async {
    const String url = '$_baseUrl/get_all_studies2.php';

    try {
      final response = await http.get(Uri.parse(url));

      print("Statistics API Response Status: ${response.statusCode}"); // Debug
      print("Statistics API Response Body: ${response.body}"); // Debug

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);

        // Cek apakah response adalah error
        if (responseData is Map && responseData['error'] == true) {
          throw Exception(responseData['message'] ?? 'Unknown error');
        }

        // Pastikan responseData adalah List
        if (responseData is List) {
          return responseData.map((e) => StudyModel.fromJson(e)).toList();
        } else {
          throw Exception(
            'Invalid response format: expected List but got ${responseData.runtimeType}',
          );
        }
      } else {
        throw Exception('HTTP Error: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in getAllStudiesForStatistics: $e");
      throw Exception('Gagal memuat data studies untuk statistik: $e');
    }
  }

  static Future<List<StudyModel>> getStudiesByMonth({
    required int month,
    required int year,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/get_studies_by_month.php?month=$month&year=$year'),
    );

    if (response.statusCode == 200) {
      final List jsonData = json.decode(response.body);
      return jsonData.map((e) => StudyModel.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data study');
    }
  }
}
