import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/models/report_model.dart';
import '../../../data/models/report_update_model.dart';
import '../../../logic/blocs/report/report_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../theme/app_theme.dart';
import 'package:intl/intl.dart';
import 'chat_screen.dart';
import 'package:latlong2/latlong.dart';
import 'location_picker_screen.dart';
import 'location_viewer_screen.dart';
class ReportDetailScreen extends StatefulWidget {
  final ReportModel report;
  const ReportDetailScreen({super.key, required this.report});

  @override
  State<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends State<ReportDetailScreen> {
  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  void _fetchInitialData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ReportBloc>().add(FetchSightings(
        token: authState.token,
        reportSlug: widget.report.slug ?? '',
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final images = [
      if (report.imageUrl != null) report.imageUrl!,
      ...?(report.reportImages?.map((i) => i.imageUrl ?? '').toList())
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: BlocListener<ReportBloc, ReportState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.successMessage!), backgroundColor: Colors.green),
            );
            context.read<ReportBloc>().add(ClearReportMessages());
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!), backgroundColor: Colors.red),
            );
            context.read<ReportBloc>().add(ClearReportMessages());
          }
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildImageCarousel(images),
              const SizedBox(height: 20),
              _buildIdentitySection(report),
              const SizedBox(height: 16),
              _buildDescriptionSection(report),
              const SizedBox(height: 16),
              _buildStatusMilestoneSection(report),
              const SizedBox(height: 16),
              _buildTimelineSection(report),
              const SizedBox(height: 30),
              _buildContactButton(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 140,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00E5FF), Color(0xFF00CCFF), Color(0xFF00B2FF)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30),
              bottomRight: Radius.circular(30),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Expanded(
                  child: Text(
                    'Detail Laporan',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 48), // Spacer for balance
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImageCarousel(List<String> images) {
    if (images.isEmpty) return const SizedBox();
    
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PageView.builder(
            itemCount: images.length,
            onPageChanged: (index) => setState(() => _currentImageIndex = index),
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
                ),
                child: GestureDetector(
                  onTap: () => _showFullScreenImage(context, images[index]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CachedNetworkImage(
                      imageUrl: images[index],
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                      errorWidget: (context, url, error) => const Icon(Icons.image_not_supported, size: 50),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(images.length, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentImageIndex == index ? const Color(0xFF00CCFF) : Colors.grey[300],
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildIdentitySection(ReportModel report) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Identitas ${report.category?.name ?? 'Barang'}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(report.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40))),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildTag(report.category?.name ?? 'Laporan', Colors.green),
              const SizedBox(width: 10),
              _buildTag(report.type == 'lost' ? 'Hilang' : 'Ditemukan', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildDescriptionSection(ReportModel report) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Deskripsi Lengkap', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40))),
          const SizedBox(height: 12),
          Text(report.description, style: const TextStyle(color: Colors.black87, height: 1.5)),
          const SizedBox(height: 20),
          const Text('Lokasi Terakhir', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40))),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LocationViewerScreen(
                    position: LatLng(report.latitude, report.longitude),
                    locationName: report.lastSeenLocation,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue[100]!),
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.red, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Klik untuk melihat di Peta', style: TextStyle(fontSize: 10, color: Colors.blue, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text(report.lastSeenLocation, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 12, color: Colors.blue),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMilestoneSection(ReportModel report) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status & Milestone (Real-time)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40))),
          const SizedBox(height: 20),
          _buildMilestoneItem('1. Laporan Dibuat (Pending)', DateFormat('dd MMM, HH:mm').format(report.createdAt ?? DateTime.now()), true, true),
          _buildMilestoneItem('2. Diverifikasi Admin (Published)', '', report.status != 'pending', true),
          _buildMilestoneItem('3. Dalam Pencarian (Process)', '', report.status == 'published' || report.status == 'finished', true),
          _buildMilestoneItem('4. Ditemukan/Selesai (Finished)', '', report.status == 'finished', false),
        ],
      ),
    );
  }

  Widget _buildMilestoneItem(String title, String subtitle, bool isCompleted, bool showLine) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? Colors.green : Colors.grey[200],
                border: Border.all(color: isCompleted ? Colors.green : Colors.grey[300]!),
              ),
              child: Icon(isCompleted ? Icons.check : Icons.circle, size: 14, color: isCompleted ? Colors.white : Colors.grey[300]),
            ),
            if (showLine)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? Colors.green : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isCompleted ? Colors.black : Colors.grey)),
              if (subtitle.isNotEmpty) Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineSection(ReportModel report) {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        final authState = context.read<AuthBloc>().state;
        final bool isOwner = authState is AuthAuthenticated && authState.user.id == report.userId;
        final sightings = state.sightings;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Timeline Penampakan (${sightings.length})', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40))),
                  if (sightings.isNotEmpty) TextButton(onPressed: () {}, child: const Text('See All')),
                ],
              ),
              const SizedBox(height: 10),
              if (state.isSightingsLoading && sightings.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (sightings.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('Belum ada laporan penampakan', style: TextStyle(color: Colors.grey)),
                  ),
                )
              else
                Column(
                  children: sightings.take(3).map((sighting) => _buildSightingItem(sighting, isOwner)).toList(),
                ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showAddSightingDialog(),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Lapor Penampakan'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF00CCFF),
                    side: const BorderSide(color: Color(0xFF00CCFF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSightingItem(ReportUpdateModel sighting, bool isOwner) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundImage: sighting.user?.avatarUrl != null ? NetworkImage(sighting.user!.avatarUrl!) : null,
                child: sighting.user?.avatarUrl == null ? const Icon(Icons.person, size: 15) : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(sighting.user?.name ?? 'Anonim', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
              Text(DateFormat('dd/MM HH:mm').format(sighting.createdAt), style: const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 8),
          Text(sighting.updateDescription, style: const TextStyle(fontSize: 13, color: Colors.black87)),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () {
              if (sighting.latitude != null && sighting.longitude != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LocationViewerScreen(
                      position: LatLng(sighting.latitude!, sighting.longitude!),
                      locationName: sighting.locationName,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Koordinat lokasi penampakan tidak tersedia')),
                );
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.location_on, size: 12, color: Colors.red),
                  const SizedBox(width: 4),
                  Flexible(child: Text(sighting.locationName, style: const TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.w500))),
                  if (sighting.latitude != null) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.open_in_new, size: 10, color: Colors.blue),
                  ]
                ],
              ),
            ),
          ),
          if (sighting.imageUrl != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: GestureDetector(
                onTap: () => _showFullScreenImage(context, sighting.imageUrl!),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: CachedNetworkImage(
                    imageUrl: sighting.imageUrl!,
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusBadge(sighting.status),
              if (isOwner)
                Row(
                  children: [
                    if (sighting.status == 'pending') ...[
                      TextButton(
                        onPressed: () => _validateSighting(sighting.id, 'invalid'),
                        child: const Text('Tolak', style: TextStyle(color: Colors.red, fontSize: 12)),
                      ),
                      ElevatedButton(
                        onPressed: () => _validateSighting(sighting.id, 'valid'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          minimumSize: const Size(60, 30),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Valid', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                    if (sighting.status == 'invalid')
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                        onPressed: () => _deleteSighting(sighting.id),
                        constraints: const BoxConstraints(),
                        padding: const EdgeInsets.all(4),
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color = Colors.orange;
    String text = 'Pending';
    if (status == 'valid') {
      color = Colors.green;
      text = 'Valid';
    } else if (status == 'invalid') {
      color = Colors.red;
      text = 'Invalid';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  void _validateSighting(int id, String status) {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ReportBloc>().add(ValidateSightingSubmitted(
        token: authState.token,
        updateId: id,
        status: status,
        reportSlug: widget.report.slug ?? '',
      ));
    }
  }

  void _deleteSighting(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Info Penampakan?'),
        content: const Text('Info penampakan yang dihapus tidak dapat dikembalikan.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<ReportBloc>().add(DeleteSightingSubmitted(
                  token: authState.token,
                  updateId: id,
                  reportSlug: widget.report.slug ?? '',
                ));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAddSightingDialog() {
    final TextEditingController descController = TextEditingController();
    final TextEditingController locController = TextEditingController();
    XFile? image;
    double? selectedLat;
    double? selectedLng;
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Laporkan Penampakan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Deskripsi Penampakan', border: OutlineInputBorder()),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locController,
                decoration: InputDecoration(
                  labelText: 'Nama Lokasi',
                  hintText: 'Pilih di Peta...',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.location_on),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.map, color: Color(0xFF00CCFF)),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LocationPickerScreen(
                            initialPosition: LatLng(-6.1754, 106.8272), // Default Jakarta
                          ),
                        ),
                      );
                      if (result is LocationResult) {
                        setModalState(() {
                          locController.text = result.address;
                          selectedLat = result.coordinates.latitude;
                          selectedLng = result.coordinates.longitude;
                        });
                      }
                    },
                  ),
                ),
              ),
              if (selectedLat != null && selectedLng != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 4),
                  child: Text(
                    'Koordinat: ${selectedLat!.toStringAsFixed(6)}, ${selectedLng!.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 12, color: Colors.green),
                  ),
                ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final XFile? img = await picker.pickImage(source: ImageSource.gallery);
                  if (img != null) setModalState(() => image = img);
                },
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.grey[300]!)),
                  child: image == null
                      ? const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.camera_alt, color: Colors.grey), Text('Tambah Foto (Opsional)', style: TextStyle(color: Colors.grey, fontSize: 12))])
                      : ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(image!.path), fit: BoxFit.cover)),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (descController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deskripsi penampakan wajib diisi')));
                      return;
                    }
                    if (locController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lokasi wajib diisi')));
                      return;
                    }
                    
                    final authState = context.read<AuthBloc>().state;
                    if (authState is AuthAuthenticated) {
                      context.read<ReportBloc>().add(CreateSightingSubmitted(
                        token: authState.token,
                        reportSlug: widget.report.slug ?? '',
                        description: descController.text,
                        locationName: locController.text,
                        latitude: selectedLat,
                        longitude: selectedLng,
                        image: image,
                      ));
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Anda belum login')));
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00CCFF), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  child: const Text('Kirim Info', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactButton() {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        final authState = context.read<AuthBloc>().state;
        final bool isOwner = authState is AuthAuthenticated && authState.user.id == widget.report.userId;
        final bool isFinished = widget.report.status == 'finished';

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: isOwner
              ? SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: isFinished
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Tandai Selesai?'),
                                content: Text(widget.report.type == 'lost' 
                                  ? 'Apakah barang Anda sudah ditemukan?' 
                                  : 'Apakah barang ini sudah dikembalikan ke pemiliknya?'),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      if (authState is AuthAuthenticated) {
                                        context.read<ReportBloc>().add(UpdateReportStatus(
                                          token: authState.token,
                                          reportSlug: widget.report.slug ?? '',
                                          status: 'finished',
                                        ));
                                        context.read<ReportBloc>().add(FetchReports());
                                        Navigator.pop(context);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: const Text('Ya, Selesai', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            );
                          },
                    icon: Icon(isFinished ? Icons.check_circle : Icons.check, color: Colors.white),
                    label: Text(isFinished ? 'Laporan Selesai' : 'Tandai Selesai', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isFinished ? Colors.grey : Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                )
              : Column(
                  children: [
                    // Tombol 1: Chat di Aplikasi
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (widget.report.user != null) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  report: widget.report,
                                  otherUser: widget.report.user!,
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.chat_outlined, color: Colors.white, size: 20),
                        label: const Text('Chat di Aplikasi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00CCFF),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Tombol 2: WhatsApp
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () => _openWhatsApp(widget.report),
                        icon: const Icon(Icons.phone, color: Colors.white, size: 20),
                        label: const Text('Hubungi via WhatsApp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  void _openWhatsApp(ReportModel report) async {
    final phoneNumber = report.user?.phoneNumber;

    if (phoneNumber == null || phoneNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nomor telepon pemilik tidak tersedia.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Format nomor: hapus awalan 0, ganti dengan 62 (kode Indonesia)
    String formattedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (formattedNumber.startsWith('0')) {
      formattedNumber = '62${formattedNumber.substring(1)}';
    } else if (!formattedNumber.startsWith('62')) {
      formattedNumber = '62$formattedNumber';
    }

    final message = Uri.encodeComponent(
      'Halo, saya menemukan laporan "${report.title}" di aplikasi FindMe. Saya ingin menghubungi Anda terkait laporan ini.',
    );

    final whatsappUrl = Uri.parse('https://wa.me/$formattedNumber?text=$message');

    try {
      if (await canLaunchUrl(whatsappUrl)) {
        await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tidak dapat membuka WhatsApp. Pastikan WhatsApp terinstal.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal membuka WhatsApp: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              panEnabled: true,
              minScale: 0.5,
              maxScale: 4,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Colors.white)),
                errorWidget: (context, url, error) => const Center(child: Icon(Icons.broken_image, color: Colors.white, size: 50)),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
