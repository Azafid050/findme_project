import 'user_model.dart';
import 'report_model.dart';

class ChatModel {
  final int id;
  final int senderId;
  final int receiverId;
  final int reportId;
  final String? message;
  final String? imagePath;
  final String? imageUrl;
  final String? audioPath;
  final String? audioUrl;
  final String type; // text, image, audio
  final bool isRead;
  final DateTime? createdAt;
  
  // Extra fields for Inbox
  final User? sender;
  final User? receiver;
  final ReportModel? report;
  final int? unreadCount;

  ChatModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.reportId,
    this.message,
    this.imagePath,
    this.imageUrl,
    this.audioPath,
    this.audioUrl,
    required this.type,
    required this.isRead,
    this.createdAt,
    this.sender,
    this.receiver,
    this.report,
    this.unreadCount,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      reportId: json['report_id'],
      message: json['message'],
      imagePath: json['image_path'],
      imageUrl: json['image_url'],
      audioPath: json['audio_path'],
      audioUrl: json['audio_url'],
      type: json['type'] ?? 'text',
      isRead: json['is_read'] is int ? json['is_read'] == 1 : json['is_read'] ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      sender: json['sender'] != null ? User.fromJson(json['sender']) : null,
      receiver: json['receiver'] != null ? User.fromJson(json['receiver']) : null,
      report: json['report'] != null ? ReportModel.fromJson(json['report']) : null,
      unreadCount: json['unread_count'],
    );
  }
}
