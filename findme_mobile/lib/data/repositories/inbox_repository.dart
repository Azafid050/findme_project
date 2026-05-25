import 'package:dio/dio.dart';
import '../models/chat_model.dart';
import '../models/notification_model.dart';
import '../../core/constants/app_constants.dart';

class InboxRepository {
  final Dio _dio = Dio();

  Future<List<ChatModel>> getChatInbox(String token, {bool isVaulted = false}) async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/chats/inbox',
        queryParameters: {'is_vaulted': isVaulted ? 1 : 0},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((e) => ChatModel.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<NotificationModel>> getNotifications(String token) async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/notifications',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((e) => NotificationModel.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<int> getUnreadNotificationCount(String token) async {
    try {
      final response = await _dio.get(
        '${AppConstants.baseUrl}/notifications/unread-count',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data['success']) {
        return response.data['unread_count'] ?? 0;
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }

  Future<bool> markNotificationsAsRead(String token) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/notifications/read-all',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteNotifications(String token, List<int> ids) async {
    try {
      final response = await _dio.post(
        '${AppConstants.baseUrl}/notifications/delete-bulk',
        data: {'ids': ids},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteChatConversation(String token, int reportId, int otherUserId) async {
    try {
      final response = await _dio.delete(
        '${AppConstants.baseUrl}/chats/conversation',
        data: {
          'report_id': reportId,
          'other_user_id': otherUserId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateChatPrivacy(
    String token, {
    required int reportId,
    required int otherUserId,
    bool? isVaulted,
    String? vaultPin,
    bool? isMuted,
    int? disappearingDuration,
  }) async {
    try {
      final Map<String, dynamic> data = {
        'report_id': reportId,
        'other_user_id': otherUserId,
      };
      if (isVaulted != null) data['is_vaulted'] = isVaulted;
      if (vaultPin != null) data['vault_pin'] = vaultPin;
      if (isMuted != null) data['is_muted'] = isMuted;
      if (disappearingDuration != null) data['disappearing_duration'] = disappearingDuration;

      final response = await _dio.post(
        '${AppConstants.baseUrl}/chats/privacy',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteSingleMessage(String token, int messageId) async {
    try {
      final response = await _dio.delete(
        '${AppConstants.baseUrl}/chats/message/$messageId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }
}
