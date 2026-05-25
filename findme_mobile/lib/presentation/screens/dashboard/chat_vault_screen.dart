import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../logic/blocs/inbox/inbox_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../../data/models/chat_model.dart';
import 'chat_screen.dart';

class ChatVaultScreen extends StatefulWidget {
  final String vaultPin;

  const ChatVaultScreen({super.key, required this.vaultPin});

  @override
  State<ChatVaultScreen> createState() => _ChatVaultScreenState();
}

class _ChatVaultScreenState extends State<ChatVaultScreen> {
  @override
  void initState() {
    super.initState();
    _fetchVaultedChats();
  }

  void _fetchVaultedChats() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<InboxBloc>().add(FetchVaultedInbox(authState.token));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E), // Premium dark layout for vault
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.lock, color: Colors.amberAccent, size: 20),
            const SizedBox(width: 8),
            const Text('Chat Vault', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: const Color(0xFF11111B),
        elevation: 4,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: BlocBuilder<InboxBloc, InboxState>(
        builder: (context, state) {
          if (state.isInboxLoading && state.chats.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF00CCFF)));
          }

          // Filter chats based on matching vault PIN
          final matchingChats = state.chats.where((chat) => chat.vaultPin == widget.vaultPin).toList();

          if (matchingChats.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.lock_person_outlined, size: 80, color: Colors.amberAccent),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Vault Kosong',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tidak ada chat terkunci untuk PIN ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  ),
                ],
              ),
            );
          }

          final authState = context.read<AuthBloc>().state;
          final myId = authState is AuthAuthenticated ? authState.user.id : 0;

          return RefreshIndicator(
            onRefresh: () async => _fetchVaultedChats(),
            child: ListView.builder(
              itemCount: matchingChats.length,
              itemBuilder: (context, index) {
                final chat = matchingChats[index];
                return _buildChatItem(chat, myId);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildChatItem(ChatModel chat, int myId) {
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
          ).then((_) => _fetchVaultedChats()); // Re-fetch vaulted chats when returned
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: hasUnread ? Colors.white.withOpacity(0.06) : Colors.white.withOpacity(0.02),
          border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.05))),
        ),
        child: Row(
          children: [
            // Avatar with locked status badge
            Stack(
              children: [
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
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: Colors.amber,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.lock, size: 10, color: Colors.black87),
                  ),
                ),
              ],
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
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        chat.createdAt != null ? _formatChatTime(chat.createdAt!) : '',
                        style: TextStyle(
                          fontSize: 11,
                          color: hasUnread ? const Color(0xFF00CCFF) : Colors.grey.shade400,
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
                            color: hasUnread ? Colors.white70 : Colors.grey.shade400,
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
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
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

  String _formatChatTime(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return DateFormat('HH:mm').format(date);
    if (diff.inDays < 7) return DateFormat('EEE').format(date);
    return DateFormat('dd/MM').format(date);
  }
}
