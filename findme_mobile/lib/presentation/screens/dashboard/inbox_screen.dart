import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../logic/blocs/inbox/inbox_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../../data/models/chat_model.dart';
import '../../../core/constants/app_constants.dart';
import 'chat_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _fetchData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<InboxBloc>().add(FetchInbox(authState.token));
      context.read<InboxBloc>().add(FetchNotifications(authState.token));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text('Inbox', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF00CCFF),
        elevation: 0,
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.chat), text: 'Pesan'),
            Tab(icon: Icon(Icons.notifications), text: 'Notifikasi'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildChatTab(),
          _buildNotificationTab(),
        ],
      ),
    );
  }

  Widget _buildChatTab() {
    return BlocBuilder<InboxBloc, InboxState>(
      builder: (context, state) {
        if (state.isInboxLoading && state.chats.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF00CCFF)));
        }

        if (state.chats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, size: 70, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text('Belum ada percakapan', style: TextStyle(color: Colors.grey, fontSize: 16)),
                const SizedBox(height: 8),
                const Text('Mulai chat dari halaman detail laporan', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          );
        }

        final authState = context.read<AuthBloc>().state;
        final myId = authState is AuthAuthenticated ? authState.user.id : 0;

        return RefreshIndicator(
          onRefresh: () async => _fetchData(),
          child: ListView.builder(
            itemCount: state.chats.length,
            itemBuilder: (context, index) {
              final chat = state.chats[index];
              return _buildChatItem(chat, myId);
            },
          ),
        );
      },
    );
  }

  Widget _buildChatItem(ChatModel chat, int myId) {
    // Tentukan siapa lawan bicaranya
    final otherUser = chat.senderId == myId ? chat.receiver : chat.sender;
    final otherName = otherUser?.name ?? 'Unknown';
    final avatarInitial = otherName.isNotEmpty ? otherName[0].toUpperCase() : '?';
    final bool hasUnread = (chat.unreadCount ?? 0) > 0;

    return InkWell(
      onTap: () {
        if (chat.report != null && otherUser != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                report: chat.report!,
                otherUser: otherUser,
              ),
            ),
          ).then((_) => _fetchData()); // Refresh inbox ketika kembali
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: hasUnread ? const Color(0xFFE8F8FF) : Colors.white,
          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: 26,
              backgroundColor: const Color(0xFF00CCFF),
              child: otherUser?.avatarUrl != null
                  ? ClipOval(
                      child: Image.network(
                        otherUser!.avatarUrl!,
                        width: 52, height: 52, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Text(avatarInitial, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                    )
                  : Text(avatarInitial, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          otherName,
                          style: TextStyle(
                            fontWeight: hasUnread ? FontWeight.bold : FontWeight.w600,
                            fontSize: 15,
                            color: const Color(0xFF1A1A40),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        chat.createdAt != null ? _formatChatTime(chat.createdAt!) : '',
                        style: TextStyle(
                          fontSize: 11,
                          color: hasUnread ? const Color(0xFF00CCFF) : Colors.grey,
                          fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          chat.message ?? '[Gambar]',
                          style: TextStyle(
                            fontSize: 13,
                            color: hasUnread ? Colors.black87 : Colors.grey,
                            fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xFF00CCFF),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${chat.unreadCount}',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                    ],
                  ),
                  if (chat.report != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '📋 ${chat.report!.title}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationTab() {
    return BlocBuilder<InboxBloc, InboxState>(
      builder: (context, state) {
        if (state.isNotificationsLoading && state.notifications.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF00CCFF)));
        }

        if (state.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_off_outlined, size: 70, color: Colors.grey[300]),
                const SizedBox(height: 16),
                const Text('Belum ada notifikasi', style: TextStyle(color: Colors.grey, fontSize: 16)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async => _fetchData(),
          child: ListView.builder(
            itemCount: state.notifications.length,
            itemBuilder: (context, index) {
              final notif = state.notifications[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: notif.isRead ? Colors.white : const Color(0xFFE8F8FF),
                  border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: _getNotifColor(notif.type).withOpacity(0.1),
                      child: Icon(_getNotifIcon(notif.type), color: _getNotifColor(notif.type), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(notif.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const SizedBox(height: 4),
                          Text(notif.message, style: const TextStyle(fontSize: 13, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text(
                            notif.createdAt != null ? _formatChatTime(notif.createdAt!) : '',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _formatChatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return DateFormat('HH:mm').format(date);
    if (diff.inDays < 7) return DateFormat('EEE').format(date);
    return DateFormat('dd/MM').format(date);
  }

  Color _getNotifColor(String type) {
    switch (type) {
      case 'chat': return Colors.blue;
      case 'update': return Colors.orange;
      case 'update_verification': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getNotifIcon(String type) {
    switch (type) {
      case 'chat': return Icons.chat;
      case 'update': return Icons.visibility;
      case 'update_verification': return Icons.verified;
      default: return Icons.notifications;
    }
  }
}
