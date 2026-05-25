import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/report_model.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/chat_model.dart';
import '../../../data/repositories/chat_repository.dart';
import '../../../logic/blocs/chat/chat_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';

class ChatScreen extends StatefulWidget {
  final ReportModel report;
  final User otherUser;

  const ChatScreen({super.key, required this.report, required this.otherUser});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late ChatBloc _chatBloc;
  Timer? _pollTimer;
  bool _isFirstLoad = true;
  int _lastMessageCount = 0;
  
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  // Audio Recording
  final AudioRecorder _audioRecorder = AudioRecorder();
  bool _isRecording = false;
  bool _isPaused = false;
  String? _recordedAudioPath;
  Timer? _recordTimer;
  int _recordDuration = 0;

  // Emojis & Waveform
  bool _showEmojis = false;
  Timer? _waveTimer;
  List<double> _waveHeights = List.generate(20, (index) => 5.0);

  // Hidden Messages
  Set<int> _hiddenMessageIds = {};

  // Audio Preview Player
  final AudioPlayer _previewPlayer = AudioPlayer();
  bool _isPreviewPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadHiddenMessages();
    
    _chatBloc = ChatBloc(chatRepository: ChatRepository());
    _fetchMessages();
    
    // Auto-refresh setiap 3 detik tanpa flicker
    _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (mounted) {
        _fetchMessages(isBackground: true);
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _recordTimer?.cancel();
    _waveTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    _audioRecorder.dispose();
    _previewPlayer.dispose();
    _chatBloc.close();
    super.dispose();
  }

  Future<void> _loadHiddenMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hiddenList = prefs.getStringList('hidden_messages') ?? [];
      if (mounted) {
        setState(() {
          _hiddenMessageIds = hiddenList.map((e) => int.tryParse(e) ?? 0).where((e) => e != 0).toSet();
        });
      }
    } catch (e) {
      print('DEBUG _loadHiddenMessages error: $e');
    }
  }

  Future<void> _hideMessage(int messageId) async {
    setState(() {
      _hiddenMessageIds.add(messageId);
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('hidden_messages', _hiddenMessageIds.map((e) => e.toString()).toList());
    } catch (e) {
      print('DEBUG _hideMessage error: $e');
    }
  }

  void _fetchMessages({bool isBackground = false}) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _chatBloc.add(FetchMessages(
        token: authState.token,
        reportId: widget.report.id!,
        otherUserId: widget.otherUser.id,
        isBackground: isBackground,
      ));
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty && _selectedImage == null && _recordedAudioPath == null) return;

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      _chatBloc.add(SendMessage(
        token: authState.token,
        receiverId: widget.otherUser.id,
        reportId: widget.report.id!,
        message: text.isNotEmpty ? text : null,
        imagePath: _selectedImage?.path,
        audioPath: _recordedAudioPath,
      ));
      
      _messageController.clear();
      setState(() {
        _selectedImage = null;
        _recordedAudioPath = null;
      });
      // Scroll to bottom immediately for better feel
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 200, // Extra padding for images
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 70,
      );
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
        _scrollToBottom();
      }
    } catch (e) {
      print('DEBUG _pickImage error: $e');
    }
  }

  void _showImageSourceOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Kirim Foto',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSourceOption(
                  icon: Icons.camera_alt_rounded,
                  label: 'Kamera',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                _buildSourceOption(
                  icon: Icons.photo_library_rounded,
                  label: 'Galeri',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.black87)),
        ],
      ),
    );
  }

  // Recording Methods
  Future<void> _startRecording() async {
    try {
      if (await Permission.microphone.request().isGranted) {
        final directory = await getTemporaryDirectory();
        final path = '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.wav';
        
        const config = RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000, // Kecilkan sedikit agar file tidak terlalu raksasa
          numChannels: 1,
        );
        await _audioRecorder.start(config, path: path);
        
        setState(() {
          _isRecording = true;
          _isPaused = false;
          _recordedAudioPath = null;
          _recordDuration = 0;
          _waveHeights = List.generate(20, (index) => 5.0);
        });

        _recordTimer?.cancel();
        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (mounted && !_isPaused) {
            setState(() {
              _recordDuration++;
            });
          }
        });

        // Bouncing Waveform Animation
        _waveTimer?.cancel();
        _waveTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
          if (mounted && !_isPaused) {
            setState(() {
              _waveHeights = List.generate(20, (index) {
                double sinVal = sin(timer.tick * 0.3 + index * 0.8);
                double height = 4.0 + (sinVal.abs() * 12.0) + (index % 2 == 0 ? 2.0 : 0.0);
                return height.clamp(4.0, 16.0);
              });
            });
          }
        });
      }
    } catch (e) {
      print('DEBUG _startRecording error: $e');
    }
  }

  Future<void> _stopRecording() async {
    try {
      _recordTimer?.cancel();
      _waveTimer?.cancel();
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _recordedAudioPath = path;
      });
    } catch (e) {
      print('DEBUG _stopRecording error: $e');
    }
  }

  Future<void> _playPreviewAudio() async {
    if (_recordedAudioPath != null) {
      if (_isPreviewPlaying) {
        await _previewPlayer.pause();
        setState(() => _isPreviewPlaying = false);
      } else {
        await _previewPlayer.play(DeviceFileSource(_recordedAudioPath!));
        setState(() => _isPreviewPlaying = true);
        _previewPlayer.onPlayerComplete.listen((event) {
          if (mounted) setState(() => _isPreviewPlaying = false);
        });
      }
    }
  }
  
  Widget _buildCircleButton(IconData icon, Color iconColor, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
    );
  }

  Future<void> _togglePauseResumeRecording() async {
    try {
      if (_isPaused) {
        await _audioRecorder.resume();
        setState(() => _isPaused = false);
      } else {
        await _audioRecorder.pause();
        setState(() => _isPaused = true);
      }
    } catch (e) {
      print('DEBUG _togglePauseResume error: $e');
    }
  }

  Future<void> _stopAndSendRecording() async {
    try {
      _recordTimer?.cancel();
      _waveTimer?.cancel();
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _isPaused = false;
        _recordedAudioPath = path;
      });
      _sendMessage();
    } catch (e) {
      print('DEBUG _stopAndSendRecording error: $e');
    }
  }

  Future<void> _cancelRecording() async {
    try {
      _recordTimer?.cancel();
      _waveTimer?.cancel();
      await _audioRecorder.stop();
      setState(() {
        _isRecording = false;
        _isPaused = false;
        _recordedAudioPath = null;
      });
    } catch (e) {
      print('DEBUG _cancelRecording error: $e');
    }
  }

  String _formatRecordDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _showFilePickerOptions() {
    _pickImage(ImageSource.gallery);
  }

  void _toggleEmojiKeyboard() {
    setState(() {
      _showEmojis = !_showEmojis;
    });
  }

  Widget _buildEmojiPicker() {
    final List<String> emojis = [
      '😊', '😂', '👍', '❤️', '🔥', '👏', '😮', '😢', '😍', '🙌',
      '🤔', '🙏', '🎉', '😎', '😜', '😭', '😡', '👀', '✨', '👌',
      '💯', '🤩', '🥳', '🥺', '💩', '🤝', '🚀', '⭐', '🎈', '⚡'
    ];
    return Container(
      height: 140,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Column(
        children: [
          Container(
            width: 40, height: 4,
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: emojis.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    final text = _messageController.text;
                    _messageController.text = text + emojis[index];
                    _messageController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _messageController.text.length),
                    );
                    setState(() {});
                  },
                  child: Center(
                    child: Text(
                      emojis[index],
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePrivacyMenu(String option, bool currentVault, bool currentMute, int currentDisappearing, String token) async {
    if (token.isEmpty) return;

    if (option == 'vault') {
      if (currentVault) {
        final success = await ChatRepository().updateChatPrivacy(
          token,
          reportId: widget.report.id!,
          otherUserId: widget.otherUser.id,
          isVaulted: false,
        );
        if (success) {
          _fetchMessages(isBackground: true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chat berhasil dikeluarkan dari Vault!')),
          );
        }
      } else {
        final pinController = TextEditingController();
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Kunci Chat dengan PIN'),
            content: TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: const InputDecoration(
                hintText: 'Masukkan 4 digit PIN',
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              TextButton(
                onPressed: () async {
                  final pin = pinController.text.trim();
                  if (pin.length == 4) {
                    Navigator.pop(context);
                    final success = await ChatRepository().updateChatPrivacy(
                      token,
                      reportId: widget.report.id!,
                      otherUserId: widget.otherUser.id,
                      isVaulted: true,
                      vaultPin: pin,
                    );
                    if (success) {
                      Navigator.pop(context); // Keluar dari detail chat
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Chat berhasil dipindahkan ke Vault!')),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('PIN harus 4 digit!')),
                    );
                  }
                },
                child: const Text('Kunci'),
              ),
            ],
          ),
        );
      }
    } else if (option == 'mute') {
      final success = await ChatRepository().updateChatPrivacy(
        token,
        reportId: widget.report.id!,
        otherUserId: widget.otherUser.id,
        isMuted: !currentMute,
      );
      if (success) {
        _fetchMessages(isBackground: true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(currentMute ? 'Notifikasi dibunyikan.' : 'Notifikasi dibisukan (Silent).')),
        );
      }
    } else if (option == 'disappearing') {
      int selectedDuration = currentDisappearing;
      showDialog(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Disappearing Messages'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<int>(
                  title: const Text('Off'),
                  value: 0,
                  groupValue: selectedDuration,
                  onChanged: (val) => setDialogState(() => selectedDuration = val!),
                ),
                RadioListTile<int>(
                  title: const Text('1 Jam'),
                  value: 1,
                  groupValue: selectedDuration,
                  onChanged: (val) => setDialogState(() => selectedDuration = val!),
                ),
                RadioListTile<int>(
                  title: const Text('24 Jam'),
                  value: 24,
                  groupValue: selectedDuration,
                  onChanged: (val) => setDialogState(() => selectedDuration = val!),
                ),
                RadioListTile<int>(
                  title: const Text('7 Hari (168 Jam)'),
                  value: 168,
                  groupValue: selectedDuration,
                  onChanged: (val) => setDialogState(() => selectedDuration = val!),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  final success = await ChatRepository().updateChatPrivacy(
                    token,
                    reportId: widget.report.id!,
                    otherUserId: widget.otherUser.id,
                    disappearingDuration: selectedDuration,
                  );
                  if (success) {
                    _fetchMessages(isBackground: true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Masa aktif pesan berhasil diubah!')),
                    );
                  }
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      );
    }
  }

  void _showDeleteMessageDialog(ChatModel msg, String token, int myId) {
    if (msg.isDeleted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Hapus Pesan dari Tampilan?'),
          content: const Text('Pesan ini sudah dihapus, apakah Anda ingin menghilangkannya dari layar Anda? (Hanya hilang di perangkat ini)'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            TextButton(
              onPressed: () {
                _hideMessage(msg.id);
                Navigator.pop(context);
              },
              child: const Text('Hilangkan', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      return;
    }
    if (msg.senderId != myId) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pesan?'),
        content: const Text('Apakah Anda ingin menghapus pesan ini untuk semua orang?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ChatRepository().deleteSingleMessage(token, msg.id);
              if (success) {
                _fetchMessages(isBackground: true);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pesan berhasil dihapus!')),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final myId = authState is AuthAuthenticated ? authState.user.id : 0;

    return BlocProvider.value(
      value: _chatBloc,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F7F6),
        appBar: AppBar(
          elevation: 2,
          backgroundColor: const Color(0xFF00CCFF),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white.withOpacity(0.2),
                backgroundImage: widget.otherUser.avatarUrl != null 
                    ? NetworkImage(widget.otherUser.avatarUrl!) 
                    : null,
                child: widget.otherUser.avatarUrl == null 
                    ? Text(
                        widget.otherUser.name.isNotEmpty ? widget.otherUser.name[0].toUpperCase() : '?',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.otherUser.name,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Laporan: ${widget.report.title}',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            BlocBuilder<ChatBloc, ChatState>(
              builder: (context, state) {
                final bool isVaulted = state.messages.isNotEmpty ? state.messages.last.isVaulted : false;
                final bool isMuted = state.messages.isNotEmpty ? state.messages.last.isMuted : false;
                final int disappearingDuration = state.messages.isNotEmpty ? state.messages.last.disappearingDuration : 0;

                return PopupMenuButton<String>(
                  icon: const Icon(Icons.grid_view_rounded, color: Colors.white),
                  onSelected: (value) {
                    _handlePrivacyMenu(
                      value, 
                      isVaulted, 
                      isMuted, 
                      disappearingDuration, 
                      authState is AuthAuthenticated ? authState.token : ''
                    );
                  },
                  itemBuilder: (BuildContext context) {
                    return [
                      PopupMenuItem(
                        value: 'vault',
                        child: Row(
                          children: [
                            Icon(isVaulted ? Icons.lock : Icons.lock_open, color: const Color(0xFF1A1A40), size: 20),
                            const SizedBox(width: 10),
                            Text(isVaulted ? 'Buka Vault Chat' : 'Chat Vaults'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'mute',
                        child: Row(
                          children: [
                            Icon(isMuted ? Icons.volume_up : Icons.volume_off, color: const Color(0xFF1A1A40), size: 20),
                            const SizedBox(width: 10),
                            Text(isMuted ? 'Bunyikan Notifikasi' : 'Silent Notifications'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'disappearing',
                        child: Row(
                          children: [
                            const Icon(Icons.timer_outlined, color: Color(0xFF1A1A40), size: 20),
                            const SizedBox(width: 10),
                            Text('Disappearing: ${disappearingDuration == 0 ? "Off" : "${disappearingDuration}h"}'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'others',
                        child: Row(
                          children: [
                            Icon(Icons.more_horiz, color: Color(0xFF1A1A40), size: 20),
                            const SizedBox(width: 10),
                            Text('Others'),
                          ],
                        ),
                      ),
                    ];
                  },
                );
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: NetworkImage('https://www.transparenttextures.com/patterns/cubes.png'),
              opacity: 0.05,
              repeat: ImageRepeat.repeat,
            ),
          ),
          child: Column(
            children: [
              // Messages
              Expanded(
                child: BlocConsumer<ChatBloc, ChatState>(
                  listener: (context, state) {
                    if (state.messages.isNotEmpty) {
                      if (_isFirstLoad) {
                        _isFirstLoad = false;
                        _lastMessageCount = state.messages.length;
                        Future.delayed(const Duration(milliseconds: 300), () => _scrollToBottom());
                      } else if (state.messages.length > _lastMessageCount) {
                        // Hanya scroll jika ada pesan BARU yang masuk
                        // DAN user sedang di bawah (atau pesan itu dari saya)
                        bool isAtBottom = _scrollController.hasClients && 
                                         _scrollController.offset >= _scrollController.position.maxScrollExtent - 100;
                        final myId = (context.read<AuthBloc>().state as AuthAuthenticated).user.id;
                        bool lastIsMe = state.messages.last.senderId == myId;

                        if (isAtBottom || lastIsMe) {
                          _scrollToBottom();
                        }
                        _lastMessageCount = state.messages.length;
                      }
                    }
                  },
                  builder: (context, state) {
                    if (state.isLoading && state.messages.isEmpty) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF00CCFF)));
                    }

                    final visibleMessages = state.messages.where((msg) => !_hiddenMessageIds.contains(msg.id)).toList();

                    if (visibleMessages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                              ),
                              child: Icon(Icons.chat_bubble_outline, size: 60, color: Colors.grey[300]),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada pesan.\nMulai percakapan sekarang!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey[500], fontSize: 14, height: 1.5),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                      itemCount: visibleMessages.length,
                      itemBuilder: (context, index) {
                        final msg = visibleMessages[index];
                        final isMe = msg.senderId == myId;
                        
                        bool showDate = false;
                        if (index == 0) {
                          showDate = true;
                        } else {
                          final prevMsg = visibleMessages[index - 1];
                          if (msg.createdAt != null && prevMsg.createdAt != null) {
                            if (msg.createdAt!.day != prevMsg.createdAt!.day) {
                              showDate = true;
                            }
                          }
                        }

                        return Column(
                          children: [
                            if (showDate && msg.createdAt != null)
                              Container(
                                margin: const EdgeInsets.symmetric(vertical: 15),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  DateFormat('EEEE, d MMMM').format(msg.createdAt!),
                                  style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
                                ),
                              ),
                            Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: GestureDetector(
                                onLongPress: () {
                                  if (authState is AuthAuthenticated) {
                                    _showDeleteMessageDialog(msg, authState.token, myId);
                                  }
                                },
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(4), // Smaller padding for images
                                  decoration: BoxDecoration(
                                    color: msg.isDeleted
                                        ? (isMe ? const Color(0xFFC0EBF7) : Colors.grey.shade200)
                                        : (isMe ? const Color(0xFF00CCFF) : Colors.white),
                                    borderRadius: BorderRadius.only(
                                      topLeft: const Radius.circular(16),
                                      topRight: const Radius.circular(16),
                                      bottomLeft: isMe ? const Radius.circular(16) : Radius.zero,
                                      bottomRight: isMe ? Radius.zero : const Radius.circular(16),
                                    ),
                                    boxShadow: [
                                      BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 5, offset: const Offset(0, 2)),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                    children: [
                                      if (msg.isDeleted)
                                        Padding(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.block_flipped, 
                                                size: 14, 
                                                color: isMe ? Colors.blueGrey.shade600 : Colors.grey.shade500
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                'Pesan ini telah dihapus',
                                                style: TextStyle(
                                                  fontSize: 13, 
                                                  color: isMe ? Colors.blueGrey.shade600 : Colors.grey.shade500,
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      else ...[
                                        // Image Display
                                        if (msg.imageUrl != null)
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 4),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(12),
                                              child: GestureDetector(
                                                onTap: () => _showFullScreenImage(context, msg.imageUrl!),
                                                child: CachedNetworkImage(
                                                  imageUrl: msg.imageUrl!,
                                                  placeholder: (context, url) => Container(
                                                    height: 200, width: 200,
                                                    color: Colors.grey[200],
                                                    child: const Center(child: CircularProgressIndicator()),
                                                  ),
                                                  errorWidget: (context, url, error) => const Icon(Icons.broken_image, size: 50),
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                        // Audio Display
                                        if (msg.audioUrl != null)
                                          VoiceMessageWidget(
                                            audioUrl: msg.audioUrl!,
                                            isMe: isMe,
                                          ),
                                        // Message Text
                                        if (msg.message != null && msg.message!.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            child: Text(
                                              msg.message!,
                                              style: TextStyle(
                                                fontSize: 14, 
                                                color: isMe ? Colors.white : Colors.black87,
                                                height: 1.3,
                                              ),
                                            ),
                                          ),
                                      ],
                                      // Timestamp
                                      Padding(
                                        padding: const EdgeInsets.only(left: 10, right: 10, bottom: 4),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              msg.createdAt != null ? DateFormat('HH:mm').format(msg.createdAt!) : '',
                                              style: TextStyle(
                                                fontSize: 9, 
                                                color: msg.isDeleted
                                                    ? (isMe ? Colors.blueGrey.shade600 : Colors.grey[500])
                                                    : (isMe ? Colors.white70 : Colors.grey[500]),
                                              ),
                                            ),
                                            if (isMe && !msg.isDeleted) ...[
                                              const SizedBox(width: 4),
                                              Icon(
                                                msg.isRead ? Icons.done_all : Icons.done,
                                                size: 12,
                                                color: msg.isRead ? Colors.white : Colors.white70,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              // Image Preview
              if (_selectedImage != null)
                Container(
                  padding: const EdgeInsets.all(10),
                  color: Colors.white,
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(File(_selectedImage!.path), height: 100, width: 100, fit: BoxFit.cover),
                          ),
                          Positioned(
                            top: 0, right: 0,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedImage = null),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                child: const Icon(Icons.close, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      const Expanded(child: Text('Siap dikirim...', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))),
                    ],
                  ),
                ),
              // Input field
              if (_isRecording)
                Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00CCFF),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.play_arrow, color: Colors.black, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 30,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: List.generate(20, (index) {
                                  return Container(
                                    width: 3,
                                    height: _waveHeights[index],
                                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(2)),
                                  );
                                }),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(_formatRecordDuration(_recordDuration), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      const SizedBox(height: 25),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildCircleButton(Icons.delete, Colors.black, () => _cancelRecording()),
                            _buildCircleButton(_isPaused ? Icons.play_arrow : Icons.pause, Colors.black, () => _togglePauseResumeRecording()),
                            _buildCircleButton(Icons.send, Colors.black, () => _stopAndSendRecording()),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 4, offset: const Offset(0, -2)),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(color: Colors.grey.shade200),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                      children: [
                                        // Emote Smiley Icon inside Capsule
                                        GestureDetector(
                                          onTap: _toggleEmojiKeyboard,
                                          child: Icon(
                                            _showEmojis ? Icons.keyboard_alt_outlined : Icons.sentiment_satisfied_alt_outlined,
                                            color: const Color(0xFF00CCFF),
                                            size: 24,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Text Field inside Capsule
                                        Expanded(
                                          child: TextField(
                                            controller: _messageController,
                                            textInputAction: TextInputAction.send,
                                            onSubmitted: (_) => _sendMessage(),
                                            onTap: () {
                                              if (_showEmojis) {
                                                setState(() => _showEmojis = false);
                                              }
                                            },
                                            onChanged: (text) => setState(() {}),
                                            style: const TextStyle(fontSize: 14),
                                            decoration: const InputDecoration(
                                              hintText: 'Message',
                                              hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                                              border: InputBorder.none,
                                              contentPadding: EdgeInsets.symmetric(vertical: 10),
                                            ),
                                          ),
                                        ),
                                        // Camera Icon inside Capsule
                                        GestureDetector(
                                          onTap: _showImageSourceOptions,
                                          child: const Icon(
                                            Icons.camera_alt_outlined,
                                            color: Color(0xFF00CCFF),
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Document Icon inside Capsule
                                        GestureDetector(
                                          onTap: _showFilePickerOptions,
                                          child: const Icon(
                                            Icons.insert_drive_file_outlined,
                                            color: Color(0xFF00CCFF),
                                            size: 22,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Send or Microphone Button Outside Capsule
                          BlocBuilder<ChatBloc, ChatState>(
                            builder: (context, state) {
                              bool showSend = _messageController.text.trim().isNotEmpty || _selectedImage != null;

                              if (showSend) {
                                return GestureDetector(
                                  onTap: state.isSending ? null : _sendMessage,
                                  child: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: const Color(0xFF00CCFF),
                                    child: state.isSending
                                        ? const SizedBox(
                                            width: 18, height: 18,
                                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                          )
                                        : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                                  ),
                                );
                              } else {
                                // Microphone icon
                                return GestureDetector(
                                  onTap: _startRecording,
                                  child: const CircleAvatar(
                                    radius: 22,
                                    backgroundColor: Color(0xFF00CCFF),
                                    child: Icon(Icons.mic, color: Colors.white, size: 20),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                      // Expand Emoji Selector if toggled
                      if (_showEmojis) ...[
                        const SizedBox(height: 8),
                        _buildEmojiPicker(),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  placeholder: (context, url) => const CircularProgressIndicator(),
                  errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.white, size: 50),
                ),
              ),
            ),
            Positioned(
              top: 40, right: 20,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VoiceMessageWidget extends StatefulWidget {
  final String audioUrl;
  final bool isMe;

  const VoiceMessageWidget({super.key, required this.audioUrl, required this.isMe});

  @override
  State<VoiceMessageWidget> createState() => _VoiceMessageWidgetState();
}

class _VoiceMessageWidgetState extends State<VoiceMessageWidget> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isDownloading = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  String? _localPath;

  @override
  void initState() {
    super.initState();
    _setupListeners();
  }

  void _setupListeners() {
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) setState(() => _duration = newDuration);
    });
    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) setState(() => _position = newPosition);
    });
    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
        // Pastikan player kembali ke awal
        _audioPlayer.seek(Duration.zero);
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        if (_localPath == null) {
          setState(() => _isDownloading = true);
          
          final directory = await getTemporaryDirectory();
          final fileName = widget.audioUrl.split('/').last;
          final savePath = '${directory.path}/$fileName';
          
          print('DEBUG Downloading audio from: ${widget.audioUrl}');
          final dio = Dio();
          await dio.download(widget.audioUrl, savePath);
          
          setState(() {
            _localPath = savePath;
            _isDownloading = false;
          });
          
          await _audioPlayer.play(DeviceFileSource(_localPath!));
        } else {
          // Jika sudah selesai diputar (posisi di 0), gunakan play lagi untuk memastikan
          if (_position == Duration.zero) {
            await _audioPlayer.play(DeviceFileSource(_localPath!));
          } else {
            await _audioPlayer.resume();
          }
        }
      }
    } catch (e) {
      if (e is DioException && e.response != null) {
        print('DEBUG Download error response: ${e.response?.data}');
      }
      print('DEBUG VoiceMessageWidget error: $e');
      setState(() => _isDownloading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memutar audio.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          GestureDetector(
            onTap: _isDownloading ? null : _togglePlay,
            child: CircleAvatar(
              radius: 15,
              backgroundColor: widget.isMe ? Colors.white24 : const Color(0xFF00CCFF).withOpacity(0.1),
              child: _isDownloading 
                ? const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70))
                : Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: widget.isMe ? Colors.white : const Color(0xFF00CCFF),
                    size: 20,
                  ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                activeTrackColor: widget.isMe ? Colors.white : const Color(0xFF00CCFF),
                inactiveTrackColor: widget.isMe ? Colors.white24 : Colors.grey[300],
                thumbColor: widget.isMe ? Colors.white : const Color(0xFF00CCFF),
              ),
              child: Slider(
                min: 0,
                max: _duration.inMilliseconds.toDouble() > 0 ? _duration.inMilliseconds.toDouble() : 1.0,
                value: _position.inMilliseconds.toDouble().clamp(0, _duration.inMilliseconds.toDouble() > 0 ? _duration.inMilliseconds.toDouble() : 1.0),
                onChanged: (value) {
                  _audioPlayer.seek(Duration(milliseconds: value.toInt()));
                },
              ),
            ),
          ),
          Text(
            _formatDuration(_isPlaying || _position != Duration.zero ? _position : _duration),
            style: TextStyle(
              fontSize: 9,
              color: widget.isMe ? Colors.white70 : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}
