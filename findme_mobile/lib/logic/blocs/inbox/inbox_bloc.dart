import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/models/notification_model.dart';
import '../../../data/repositories/inbox_repository.dart';

// Events
abstract class InboxEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class FetchInbox extends InboxEvent {
  final String token;
  FetchInbox(this.token);
  @override
  List<Object?> get props => [token];
}

class FetchVaultedInbox extends InboxEvent {
  final String token;
  FetchVaultedInbox(this.token);
  @override
  List<Object?> get props => [token];
}

class FetchNotifications extends InboxEvent {
  final String token;
  FetchNotifications(this.token);
  @override
  List<Object?> get props => [token];
}

class FetchUnreadCount extends InboxEvent {
  final String token;
  FetchUnreadCount(this.token);
  @override
  List<Object?> get props => [token];
}

class MarkAllAsRead extends InboxEvent {
  final String token;
  MarkAllAsRead(this.token);
  @override
  List<Object?> get props => [token];
}

class ToggleSelection extends InboxEvent {
  final int id;
  ToggleSelection(this.id);
  @override
  List<Object?> get props => [id];
}

class SelectAllNotifications extends InboxEvent {
  @override
  List<Object?> get props => [];
}

class ClearSelection extends InboxEvent {
  @override
  List<Object?> get props => [];
}

class DeleteSelectedNotifications extends InboxEvent {
  final String token;
  DeleteSelectedNotifications(this.token);
  @override
  List<Object?> get props => [token];
}

class DeleteChatConversation extends InboxEvent {
  final String token;
  final int reportId;
  final int otherUserId;
  DeleteChatConversation({required this.token, required this.reportId, required this.otherUserId});
  @override
  List<Object?> get props => [token, reportId, otherUserId];
}

// States
class InboxState extends Equatable {
  final List<ChatModel> chats;
  final List<NotificationModel> notifications;
  final int unreadCount;
  final bool isInboxLoading;
  final bool isNotificationsLoading;
  final List<int> selectedIds;

  const InboxState({
    this.chats = const [],
    this.notifications = const [],
    this.unreadCount = 0,
    this.isInboxLoading = false,
    this.isNotificationsLoading = false,
    this.selectedIds = const [],
  });

  InboxState copyWith({
    List<ChatModel>? chats,
    List<NotificationModel>? notifications,
    int? unreadCount,
    bool? isInboxLoading,
    bool? isNotificationsLoading,
    List<int>? selectedIds,
  }) {
    return InboxState(
      chats: chats ?? this.chats,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      isInboxLoading: isInboxLoading ?? this.isInboxLoading,
      isNotificationsLoading: isNotificationsLoading ?? this.isNotificationsLoading,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }

  @override
  List<Object?> get props => [chats, notifications, unreadCount, isInboxLoading, isNotificationsLoading, selectedIds];
}

// Bloc
class InboxBloc extends Bloc<InboxEvent, InboxState> {
  final InboxRepository inboxRepository;

  InboxBloc({required this.inboxRepository}) : super(const InboxState()) {
    on<FetchInbox>(_onFetchInbox);
    on<FetchVaultedInbox>(_onFetchVaultedInbox);
    on<FetchNotifications>(_onFetchNotifications);
    on<FetchUnreadCount>(_onFetchUnreadCount);
    on<MarkAllAsRead>(_onMarkAllAsRead);
    on<ToggleSelection>(_onToggleSelection);
    on<SelectAllNotifications>(_onSelectAllNotifications);
    on<ClearSelection>(_onClearSelection);
    on<DeleteSelectedNotifications>(_onDeleteSelectedNotifications);
    on<DeleteChatConversation>(_onDeleteChatConversation);
  }

  Future<void> _onFetchInbox(FetchInbox event, Emitter<InboxState> emit) async {
    emit(state.copyWith(isInboxLoading: true));
    final chats = await inboxRepository.getChatInbox(event.token, isVaulted: false);
    emit(state.copyWith(chats: chats, isInboxLoading: false));
  }

  Future<void> _onFetchVaultedInbox(FetchVaultedInbox event, Emitter<InboxState> emit) async {
    emit(state.copyWith(isInboxLoading: true));
    final chats = await inboxRepository.getChatInbox(event.token, isVaulted: true);
    emit(state.copyWith(chats: chats, isInboxLoading: false));
  }

  Future<void> _onFetchNotifications(FetchNotifications event, Emitter<InboxState> emit) async {
    emit(state.copyWith(isNotificationsLoading: true));
    final notifications = await inboxRepository.getNotifications(event.token);
    emit(state.copyWith(notifications: notifications, isNotificationsLoading: false));
    add(FetchUnreadCount(event.token));
  }

  Future<void> _onFetchUnreadCount(FetchUnreadCount event, Emitter<InboxState> emit) async {
    final count = await inboxRepository.getUnreadNotificationCount(event.token);
    emit(state.copyWith(unreadCount: count));
  }

  Future<void> _onMarkAllAsRead(MarkAllAsRead event, Emitter<InboxState> emit) async {
    final success = await inboxRepository.markNotificationsAsRead(event.token);
    if (success) {
      emit(state.copyWith(unreadCount: 0));
      add(FetchNotifications(event.token));
    }
  }

  void _onToggleSelection(ToggleSelection event, Emitter<InboxState> emit) {
    final updatedSelection = List<int>.from(state.selectedIds);
    if (updatedSelection.contains(event.id)) {
      updatedSelection.remove(event.id);
    } else {
      updatedSelection.add(event.id);
    }
    emit(state.copyWith(selectedIds: updatedSelection));
  }

  void _onClearSelection(ClearSelection event, Emitter<InboxState> emit) {
    emit(state.copyWith(selectedIds: []));
  }

  void _onSelectAllNotifications(SelectAllNotifications event, Emitter<InboxState> emit) {
    if (state.selectedIds.length == state.notifications.length && state.notifications.isNotEmpty) {
      emit(state.copyWith(selectedIds: []));
    } else {
      final allIds = state.notifications.map((n) => n.id).toList();
      emit(state.copyWith(selectedIds: allIds));
    }
  }

  Future<void> _onDeleteSelectedNotifications(DeleteSelectedNotifications event, Emitter<InboxState> emit) async {
    if (state.selectedIds.isEmpty) return;
    
    final success = await inboxRepository.deleteNotifications(event.token, state.selectedIds);
    if (success) {
      final remainingNotifications = state.notifications.where((n) => !state.selectedIds.contains(n.id)).toList();
      emit(state.copyWith(notifications: remainingNotifications, selectedIds: []));
      add(FetchUnreadCount(event.token));
    }
  }

  Future<void> _onDeleteChatConversation(DeleteChatConversation event, Emitter<InboxState> emit) async {
    final success = await inboxRepository.deleteChatConversation(event.token, event.reportId, event.otherUserId);
    if (success) {
      add(FetchInbox(event.token));
    }
  }
}
