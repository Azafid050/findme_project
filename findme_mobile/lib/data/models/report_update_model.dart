import 'user_model.dart';
import 'report_model.dart';

class ReportUpdateModel {
  final int id;
  final int reportId;
  final int userId;
  final String updateDescription;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final String? imagePath;
  final String? imageUrl;
  final String status; // pending, valid, invalid
  final DateTime createdAt;
  final User? user;
  final ReportModel? report;

  ReportUpdateModel({
    required this.id,
    required this.reportId,
    required this.userId,
    required this.updateDescription,
    required this.locationName,
    this.latitude,
    this.longitude,
    this.imagePath,
    this.imageUrl,
    required this.status,
    required this.createdAt,
    this.user,
    this.report,
  });

  factory ReportUpdateModel.fromJson(Map<String, dynamic> json) {
    return ReportUpdateModel(
      id: json['id'],
      reportId: json['report_id'],
      userId: json['user_id'],
      updateDescription: json['update_description'],
      locationName: json['location_name'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      imagePath: json['image_path'],
      imageUrl: json['image_url'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      report: json['report'] != null ? ReportModel.fromJson(json['report']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_id': reportId,
      'user_id': userId,
      'update_description': updateDescription,
      'location_name': locationName,
      'latitude': latitude,
      'longitude': longitude,
      'image_path': imagePath,
      'image_url': imageUrl,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'user': user?.toJson(),
    };
  }
}
