import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../logic/blocs/inbox/inbox_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../theme/app_theme.dart';
import 'chat_screen.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> with SingleTickerProviderStateMixin {
  bool _isSelectionMode = false;
  final TextEditingController _searchController = TextEditingController();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
    
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<InboxBloc>().add(FetchInbox(authState.token));
      context.read<InboxBloc>().add(FetchNotifications(authState.token));
    }
  }

  void _handleTabSelection() {
    if (_tabController.index == 1 && !_tabController.indexIsChanging) {
      // Mark as read when entering notifications tab
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        context.read<InboxBloc>().add(MarkAllAsRead(authState.token));
      }
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Column(
        children: [
          _buildHeader(),
          TabBar(
            controller: _tabController,
            labelColor: const Color(0xFF00CCFF),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF00CCFF),
            tabs: const [
              Tab(text: 'Pesan'),
              Tab(text: 'Notifikasi'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMessagesTab(),
                _buildNotificationsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 180,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00E5FF), Color(0xFF00CCFF)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          SizedBox(
            height: 48,
            child: Stack(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(left: 10),
                    child: Text('FindMe', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
                const Align(
                  alignment: Alignment.center,
                  child: Text('Inbox Pesan', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: BlocBuilder<InboxBloc, InboxState>(
                    builder: (context, inboxState) {
                      return Stack(
                        children: [
                          IconButton(
                            icon: Icon(_isSelectionMode ? Icons.delete : Icons.notifications_none, color: Colors.white),
                            onPressed: () {
                              if (_isSelectionMode) {
                                _showDeleteConfirm();
                              } else {
                                _tabController.animateTo(1);
                              }
                            },
                          ),
                          if (!_isSelectionMode && inboxState.unreadCount > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                constraints: const BoxConstraints(minWidth: 12, minHeight: 12),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {});
              },
              decoration: const InputDecoration(
                hintText: 'Cari Nama User',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesTab() {
    return BlocBuilder<InboxBloc, InboxState>(
      builder: (context, state) {
        if (state.isInboxLoading && state.chats.isEmpty) return const Center(child: CircularProgressIndicator());
        
        final authState = context.read<AuthBloc>().state;
        final myId = authState is AuthAuthenticated ? authState.user.id : 0;

        // Filter chat berdasarkan nama user
        final filteredChats = state.chats.where((chat) {
          final otherUser = chat.senderId == myId ? chat.receiver : chat.sender;
          final otherName = otherUser?.name ?? 'Unknown';
          return otherName.toLowerCase().contains(_searchController.text.toLowerCase());
        }).toList();

        if (filteredChats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 10),
                Text(
                  _searchController.text.isEmpty ? 'Belum ada pesan' : 'User tidak ditemukan', 
                  style: const TextStyle(color: Colors.grey)
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredChats.length,
          itemBuilder: (context, index) {
            final chat = filteredChats[index];
            // Tentukan siapa lawan bicaranya
            final otherUser = chat.senderId == myId ? chat.receiver : chat.sender;
            final otherName = otherUser?.name ?? 'Unknown';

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
                  ).then((_) {
                    // Refresh inbox saat kembali
                    if (authState is AuthAuthenticated) {
                      context.read<InboxBloc>().add(FetchInbox(authState.token));
                      context.read<InboxBloc>().add(FetchUnreadCount(authState.token));
                    }
                  });
                }
              },
              onLongPress: () {
                if (chat.reportId != null && otherUser?.id != null) {
                  _showChatDeleteConfirm(chat.reportId!, otherUser!.id!);
                }
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: const Color(0xFF00CCFF).withOpacity(0.1),
                      backgroundImage: otherUser?.avatarUrl != null 
                          ? NetworkImage(otherUser!.avatarUrl!) 
                          : NetworkImage('https://ui-avatars.com/api/?name=$otherName&background=random') as ImageProvider,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(otherName, style: const TextStyle(fontWeight: FontWeight.bold)),
                              Text(_formatTime(chat.createdAt), style: const TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            chat.message ?? 'Mengirim gambar', 
                            maxLines: 1, 
                            overflow: TextOverflow.ellipsis, 
                            style: const TextStyle(fontSize: 12, color: Colors.grey)
                          ),
                          if (chat.report != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '📦 ${chat.report!.title}',
                                style: TextStyle(fontSize: 10, color: Colors.grey[400], fontStyle: FontStyle.italic),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if ((chat.unreadCount ?? 0) > 0)
                      Container(
                        padding: const EdgeInsets.all(6),
                        margin: const EdgeInsets.only(left: 8),
                        decoration: const BoxDecoration(color: Color(0xFF00CCFF), shape: BoxShape.circle),
                        child: Text('${chat.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNotificationsTab() {
    return BlocBuilder<InboxBloc, InboxState>(
      builder: (context, state) {
        if (state.isNotificationsLoading && state.notifications.isEmpty) return const Center(child: CircularProgressIndicator());
        if (state.notifications.isEmpty) return const Center(child: Text('Belum ada notifikasi'));

        return Column(
          children: [
            if (_isSelectionMode)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(
                  children: [
                    Checkbox(
                      value: state.selectedIds.length == state.notifications.length && state.notifications.isNotEmpty,
                      activeColor: const Color(0xFF00CCFF),
                      onChanged: (val) {
                        context.read<InboxBloc>().add(SelectAllNotifications());
                      },
                    ),
                    const Text('Pilih Semua', style: TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text('${state.selectedIds.length} Terpilih', style: const TextStyle(color: Color(0xFF00CCFF), fontWeight: FontWeight.bold)),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: () {
                        setState(() => _isSelectionMode = false);
                        context.read<InboxBloc>().add(ClearSelection());
                      },
                      child: const Text('Batal', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: state.notifications.length,
                itemBuilder: (context, index) {
                  final notification = state.notifications[index];
                  final isSelected = state.selectedIds.contains(notification.id);

                  return GestureDetector(
                    onLongPress: () {
                      if (!_isSelectionMode) {
                        setState(() => _isSelectionMode = true);
                        context.read<InboxBloc>().add(ToggleSelection(notification.id));
                      }
                    },
                    onTap: () {
                      if (_isSelectionMode) {
                        context.read<InboxBloc>().add(ToggleSelection(notification.id));
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blue[50] : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: isSelected ? Border.all(color: const Color(0xFF00CCFF)) : null,
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5)],
                      ),
                      child: Row(
                        children: [
                          if (_isSelectionMode)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Checkbox(
                                value: isSelected,
                                activeColor: const Color(0xFF00CCFF),
                                onChanged: (val) => context.read<InboxBloc>().add(ToggleSelection(notification.id)),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: (notification.readAt == null) ? const Color(0xFF00CCFF).withOpacity(0.1) : Colors.grey[100],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.notifications_outlined, 
                              color: (notification.readAt == null) ? const Color(0xFF00CCFF) : Colors.grey,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(child: Text(notification.title, style: TextStyle(fontWeight: (notification.readAt == null) ? FontWeight.bold : FontWeight.normal, fontSize: 14))),
                                    if (notification.readAt == null)
                                      Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                                  ],
                                ),
                                Text(notification.message, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '';
    return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showDeleteConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Notifikasi?'),
        content: const Text('Apakah Anda yakin ingin menghapus notifikasi yang dipilih?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<InboxBloc>().add(DeleteSelectedNotifications(authState.token));
              }
              Navigator.pop(context);
              setState(() => _isSelectionMode = false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showChatDeleteConfirm(int reportId, int otherUserId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Percakapan?'),
        content: const Text('Seluruh riwayat pesan dengan pengguna ini untuk laporan tersebut akan dihapus dari tampilan Anda.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<InboxBloc>().add(DeleteChatConversation(
                  token: authState.token,
                  reportId: reportId,
                  otherUserId: otherUserId,
                ));
              }
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
