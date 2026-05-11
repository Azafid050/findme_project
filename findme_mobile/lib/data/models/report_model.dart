import 'user_model.dart';
import 'category_model.dart';

class ReportModel {
  final int? id;
  final int userId;
  final int categoryId;
  final String type; // lost, found
  final String title;
  final String? slug;
  final String description;
  final String lastSeenLocation;
  final double latitude;
  final double longitude;
  final String status; // pending, published, finished, rejected
  final String? imagePath;
  final String? imageUrl;
  final User? user;
  final CategoryModel? category;
  final List<ReportImageModel>? reportImages;
  final DateTime? createdAt;

  ReportModel({
    this.id,
    required this.userId,
    required this.categoryId,
    required this.type,
    required this.title,
    this.slug,
    required this.description,
    required this.lastSeenLocation,
    required this.latitude,
    required this.longitude,
    required this.status,
    this.imagePath,
    this.imageUrl,
    this.user,
    this.category,
    this.reportImages,
    this.createdAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'],
      userId: json['user_id'],
      categoryId: json['category_id'],
      type: json['type'],
      title: json['title'],
      slug: json['slug'],
      description: json['description'],
      lastSeenLocation: json['last_seen_location'],
      latitude: _parseCoordinate(json['latitude']),
      longitude: _parseCoordinate(json['longitude']),
      status: json['status'],
      imagePath: json['image_path'],
      imageUrl: json['image_url'],
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
      reportImages: json['report_images'] != null
          ? (json['report_images'] as List).map((i) => ReportImageModel.fromJson(i)).toList()
          : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'type': type,
      'title': title,
      'description': description,
      'last_seen_location': lastSeenLocation,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'image_path': imagePath,
    };
  }

  static double _parseCoordinate(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) {
      if (val.isEmpty) return 0.0;
      return double.tryParse(val) ?? 0.0;
    }
    return 0.0;
  }
}

class ReportImageModel {
  final int id;
  final int reportId;
  final String imagePath;
  final String? imageUrl;

  ReportImageModel({
    required this.id,
    required this.reportId,
    required this.imagePath,
    this.imageUrl,
  });

  factory ReportImageModel.fromJson(Map<String, dynamic> json) {
    return ReportImageModel(
      id: json['id'],
      reportId: json['report_id'],
      imagePath: json['image_path'],
      imageUrl: json['image_url'],
    );
  }
}
