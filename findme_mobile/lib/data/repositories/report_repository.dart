import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:shared_preferences/shared_preferences.dart';
import '../models/report_model.dart';
import '../models/category_model.dart';
import '../models/report_update_model.dart';
import '../../core/constants/app_constants.dart';

class ReportRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    headers: {
      'Accept': 'application/json',
    },
  ));

  Future<List<ReportModel>> getReports({String? search, String? category, String? type}) async {
    try {
      final response = await _dio.get('/reports', queryParameters: {
        if (search != null) 'search': search,
        if (category != null) 'category': category,
        if (type != null) 'type': type,
      });
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((i) => ReportModel.fromJson(i))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get('/categories');
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((i) => CategoryModel.fromJson(i))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> createReport({
    required String token,
    required int categoryId,
    required String type,
    required String title,
    required String description,
    required String lastSeenLocation,
    required double latitude,
    required double longitude,
    XFile? image,
    List<XFile>? galleryImages,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'category_id': categoryId,
        'type': type,
        'title': title,
        'description': description,
        'last_seen_location': lastSeenLocation,
        'latitude': latitude,
        'longitude': longitude,
      });

      if (image != null) {
        if (kIsWeb) {
          formData.files.add(MapEntry(
            'image',
            MultipartFile.fromBytes(await image.readAsBytes(), filename: image.name),
          ));
        } else {
          formData.files.add(MapEntry(
            'image',
            await MultipartFile.fromFile(image.path, filename: image.name),
          ));
        }
      }

      if (galleryImages != null && galleryImages.isNotEmpty) {
        for (var file in galleryImages) {
          if (kIsWeb) {
            formData.files.add(MapEntry(
              'images[]',
              MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name),
            ));
          } else {
            formData.files.add(MapEntry(
              'images[]',
              await MultipartFile.fromFile(file.path, filename: file.name),
            ));
          }
        }
      }

      final response = await _dio.post(
        '/reports',
        data: formData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      return response.data;
    } on DioException catch (e) {
      return e.response?.data ?? {'success': false, 'message': 'Create report failed'};
    }
  }

  Future<List<ReportModel>> getMyReports(String token, {String? status}) async {
    try {
      final response = await _dio.get(
        '/my-reports',
        queryParameters: status != null ? {'status': status} : null,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((e) => ReportModel.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> deleteReport(String token, String slug) async {
    try {
      final response = await _dio.delete(
        '/reports/$slug',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return {
        'success': response.data['success'],
        'message': response.data['message'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Gagal menghapus laporan',
      };
    }
  }

  Future<Map<String, dynamic>> updateReportStatus(String token, String reportSlug, String status) async {
    try {
      final response = await _dio.post(
        '/reports/$reportSlug',
        data: {'status': status},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } on DioException catch (e) {
      return e.response?.data ?? {'success': false, 'message': 'Gagal update status laporan'};
    }
  }

  // --- SIGHTINGS / REPORT UPDATES ---
  Future<List<ReportUpdateModel>> getSightings(String token, String reportSlug) async {
    try {
      final response = await _dio.get(
        '/reports/$reportSlug/updates',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((i) => ReportUpdateModel.fromJson(i))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<ReportUpdateModel>> getMySightings(String token) async {
    try {
      final response = await _dio.get(
        '/my-sightings',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      print('DEBUG MY SIGHTINGS RESPONSE: ${response.data}');
      if (response.data['success']) {
        return (response.data['data'] as List).map((i) {
          try {
            return ReportUpdateModel.fromJson(i);
          } catch (err, stack) {
            print('DEBUG PARSING ERROR for sighting: $i');
            print('DEBUG PARSING ERROR details: $err');
            print('DEBUG PARSING ERROR stack: $stack');
            throw err;
          }
        }).toList();
      }
      return [];
    } catch (e) {
      print('DEBUG MY SIGHTINGS ERROR: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> addSighting({
    required String token,
    required String reportSlug,
    required String description,
    required String locationName,
    double? latitude,
    double? longitude,
    dynamic image,
  }) async {
    try {
      Map<String, dynamic> data = {
        'update_description': description,
        'location_name': locationName,
      };
      if (latitude != null) data['latitude'] = latitude;
      if (longitude != null) data['longitude'] = longitude;
      
      if (image != null) {
        if (kIsWeb) {
          data['image'] = MultipartFile.fromBytes(await image.readAsBytes(), filename: image.name);
        } else {
          data['image'] = await MultipartFile.fromFile(image.path, filename: image.name);
        }
      }

      FormData formData = FormData.fromMap(data);

      final response = await _dio.post(
        '/reports/$reportSlug/updates',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } on DioException catch (e) {
      return e.response?.data ?? {'success': false, 'message': 'Gagal mengirim komentar'};
    }
  }

  Future<Map<String, dynamic>> updateSightingStatus(int updateId, String status) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    try {
      final response = await _dio.put(
        '/updates/$updateId/status',
        data: {'status': status},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } on DioException catch (e) {
      return e.response?.data ?? {'success': false, 'message': 'Gagal memvalidasi komentar'};
    }
  }

  Future<Map<String, dynamic>> deleteSighting(int updateId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    try {
      final response = await _dio.delete(
        '/updates/$updateId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } on DioException catch (e) {
        return e.response?.data ?? {'success': false, 'message': 'Gagal menghapus komentar'};
    }
  }
}
