import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/repositories/chat_repository.dart';

// Events
abstract class ChatEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchMessages extends ChatEvent {
  final String token;
  final int reportId;
  final int otherUserId;
  final bool isBackground;

  FetchMessages({
    required this.token, 
    required this.reportId, 
    required this.otherUserId, 
    this.isBackground = false
  });

  @override
  List<Object?> get props => [token, reportId, otherUserId, isBackground];
}

class SendMessage extends ChatEvent {
  final String token;
  final int receiverId;
  final int reportId;
  final String? message;
  final String? imagePath;
  final String? audioPath;

  SendMessage({
    required this.token, 
    required this.receiverId, 
    required this.reportId, 
    this.message, 
    this.imagePath,
    this.audioPath,
  });

  @override
  List<Object?> get props => [token, receiverId, reportId, message, imagePath, audioPath];
}

// States
class ChatState extends Equatable {
  final List<ChatModel> messages;
  final bool isLoading;
  final bool isSending;
  final String? errorMessage;
  final String? successMessage;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.isSending = false,
    this.errorMessage,
    this.successMessage,
  });

  ChatState copyWith({
    List<ChatModel>? messages,
    bool? isLoading,
    bool? isSending,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [messages, isLoading, isSending, errorMessage, successMessage];
}

// Bloc
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository chatRepository;

  ChatBloc({required this.chatRepository}) : super(const ChatState()) {
    on<FetchMessages>(_onFetchMessages);
    on<SendMessage>(_onSendMessage);
  }

  Future<void> _onFetchMessages(FetchMessages event, Emitter<ChatState> emit) async {
    if (!event.isBackground) {
      emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));
    }
    final messages = await chatRepository.getMessages(event.token, event.reportId, event.otherUserId);
    emit(state.copyWith(messages: messages, isLoading: false));
  }

  Future<void> _onSendMessage(SendMessage event, Emitter<ChatState> emit) async {
    emit(state.copyWith(isSending: true, clearError: true, clearSuccess: true));
    final response = await chatRepository.sendMessage(
      token: event.token,
      receiverId: event.receiverId,
      reportId: event.reportId,
      message: event.message,
      imagePath: event.imagePath,
      audioPath: event.audioPath,
    );

    if (response['success'] == true) {
      // Refresh messages after sending
      final messages = await chatRepository.getMessages(event.token, event.reportId, event.receiverId);
      emit(state.copyWith(messages: messages, isSending: false, successMessage: 'Pesan terkirim'));
    } else {
      emit(state.copyWith(isSending: false, errorMessage: response['message']));
    }
  }
}
