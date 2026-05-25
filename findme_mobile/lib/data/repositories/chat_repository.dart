import 'package:dio/dio.dart';
import '../models/chat_model.dart';
import '../../core/constants/app_constants.dart';

class ChatRepository {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: AppConstants.baseUrl,
    headers: {'Accept': 'application/json'},
  ));

  /// Ambil riwayat chat antara user saya dan user lain untuk laporan tertentu
  Future<List<ChatModel>> getMessages(String token, int reportId, int otherUserId) async {
    try {
      final response = await _dio.get(
        '/chats/$reportId/$otherUserId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.data['success']) {
        return (response.data['data'] as List)
            .map((e) => ChatModel.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      print('DEBUG getMessages error: $e');
      return [];
    }
  }

  /// Kirim pesan baru (Mendukung Teks & Gambar)
  Future<Map<String, dynamic>> sendMessage({
    required String token,
    required int receiverId,
    required int reportId,
    String? message,
    String? imagePath,
    String? audioPath,
  }) async {
    try {
      final Map<String, dynamic> dataMap = {
        'receiver_id': receiverId,
        'report_id': reportId,
        'message': message,
      };

      if (imagePath != null) {
        dataMap['image'] = await MultipartFile.fromFile(imagePath);
      }

      if (audioPath != null) {
        String fileName = audioPath.split('/').last;
        dataMap['audio'] = await MultipartFile.fromFile(
          audioPath,
          filename: fileName,
        );
      }

      final response = await _dio.post(
        '/chats',
        data: FormData.fromMap(dataMap),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (e) {
      if (e is DioException && e.response != null) {
        print('DEBUG sendMessage validation errors: ${e.response?.data}');
      }
      print('DEBUG sendMessage error: $e');
      return {'success': false, 'message': 'Gagal mengirim pesan'};
    }
  }

  /// Hapus riwayat percakapan (Soft Delete per User)
  Future<bool> deleteConversation(String token, int reportId, int otherUserId) async {
    try {
      final response = await _dio.delete(
        '/chats/conversation',
        data: {
          'report_id': reportId,
          'other_user_id': otherUserId,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      print('DEBUG deleteConversation error: $e');
      return false;
    }
  }

  /// Ubah pengaturan privasi (Vault, Mute, Disappearing Messages)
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
        '/chats/privacy',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      print('DEBUG updateChatPrivacy error: $e');
      return false;
    }
  }

  /// Menghapus pesan tunggal (unsend)
  Future<bool> deleteSingleMessage(String token, int messageId) async {
    try {
      final response = await _dio.delete(
        '/chats/message/$messageId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data['success'] == true;
    } catch (e) {
      print('DEBUG deleteSingleMessage error: $e');
      return false;
    }
  }
}
