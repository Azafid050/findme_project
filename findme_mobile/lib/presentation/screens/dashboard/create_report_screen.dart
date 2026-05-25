import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart'; 
import 'package:latlong2/latlong.dart';
import '../../../logic/blocs/report/report_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../theme/app_theme.dart';
import 'location_picker_screen.dart';
import 'report_success_screen.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _locationTextController = TextEditingController();
  
  String _type = 'lost'; // lost or found
  int? _selectedCategoryId;
  LatLng? _selectedCoordinates;
  bool _isPopping = false;
  
  XFile? _coverImage;
  List<XFile> _galleryImages = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    context.read<ReportBloc>().add(FetchCategories());
  }

  Future<void> _pickCoverImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _coverImage = pickedFile);
    }
  }

  Future<void> _pickGalleryImages() async {
    final pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _galleryImages.addAll(pickedFiles);
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih kategori laporan')));
      return;
    }
    
    if (_selectedCoordinates == null) {
      _selectedCoordinates = const LatLng(-6.1754, 106.8272); // Default Jakarta
    }

    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<ReportBloc>().add(CreateReportSubmitted(
        token: authState.token,
        categoryId: _selectedCategoryId!,
        type: _type,
        title: _titleController.text,
        description: _descController.text,
        lastSeenLocation: _locationTextController.text,
        latitude: _selectedCoordinates!.latitude,
        longitude: _selectedCoordinates!.longitude,
        image: _coverImage,
        galleryImages: _galleryImages,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: const Color(0xFF00D2FF),
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        title: SizedBox(
          height: 30,
          child: Stack(
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('FindMe', style: TextStyle(color: Color(0x66000000), fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const Align(
                alignment: Alignment.center,
                child: Text('Buat Laporan', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.shortcut, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
      body: BlocListener<ReportBloc, ReportState>(
        listenWhen: (previous, current) => 
          (previous.successMessage != current.successMessage && current.successMessage != null) || 
          (previous.errorMessage != current.errorMessage && current.errorMessage != null),
        listener: (context, state) {
          if (state.successMessage != null && !_isPopping) {
            _isPopping = true;
            // Beritahu dashboard untuk refresh
            context.read<ReportBloc>().add(FetchReports());
            // Pindah ke halaman sukses
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ReportSuccessScreen()),
            );
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!), 
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              )
            );
            context.read<ReportBloc>().add(ClearReportMessages());
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTypeSelector(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('Judul Laporan'),
                const SizedBox(height: 8),
                _buildTextField('', _titleController, 'Anak hilang'),
                const SizedBox(height: 24),
                
                _buildSectionHeader('Deskripsi & Lokasi'),
                const SizedBox(height: 16),
                _buildTextField('Deskripsi lengkap', _descController, 'anak laki laki umur 10 tahun...', maxLines: 4),
                const SizedBox(height: 16),
                _buildLocationPicker(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('Kategori Laporan'),
                const SizedBox(height: 16),
                _buildCategorySelector(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('Foto-foto'),
                const SizedBox(height: 16),
                _buildImageUploadSection(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('Status & Submit'),
                const SizedBox(height: 16),
                _buildStatusInfo(),
                const SizedBox(height: 30),
                
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: BlocBuilder<ReportBloc, ReportState>(
                    builder: (context, state) {
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4C4DFF),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 0,
                        ),
                        onPressed: state.isCreateLoading ? null : _submit,
                        child: state.isCreateLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Kirim Laporan', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40)),
    );
  }

  Widget _buildCategorySelector() {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        final categories = state.categories;

        if (state.isCategoriesLoading && categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((cat) {
              bool isSelected = _selectedCategoryId == cat.id;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: ChoiceChip(
                  label: Text(cat.name, style: TextStyle(color: isSelected ? Colors.white : Colors.grey[700])),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _selectedCategoryId = cat.id),
                  selectedColor: const Color(0xFF00D2FF),
                  backgroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10), 
                    side: BorderSide(color: isSelected ? const Color(0xFF00D2FF) : Colors.grey[300]!)
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tipe Laporan', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A40), fontSize: 14)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _type = 'found'),
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: _type == 'found' ? const Color(0xFF4CAF50) : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _type == 'found' ? const Color(0xFF4CAF50) : Colors.grey[300]!),
                    boxShadow: _type == 'found' ? [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 32, color: _type == 'found' ? Colors.white : Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text('Ditemukan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _type == 'found' ? Colors.white : Colors.grey[500])),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _type = 'lost'),
                child: Container(
                  height: 110,
                  decoration: BoxDecoration(
                    color: _type == 'lost' ? Colors.red : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _type == 'lost' ? Colors.red : Colors.grey[300]!),
                    boxShadow: _type == 'lost' ? [BoxShadow(color: Colors.red.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.warning_rounded, size: 32, color: _type == 'lost' ? Colors.white : Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text('Hilang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: _type == 'lost' ? Colors.white : Colors.grey[500])),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, String hint, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A40), fontSize: 14)),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF00D2FF))),
          ),
          validator: (val) => val == null || val.isEmpty ? 'Field ini wajib diisi' : null,
        ),
      ],
    );
  }

  Widget _buildLocationPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Lokasi Terakhir', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1A40), fontSize: 14)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _locationTextController,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Pilih lokasi...',
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            suffixIcon: IconButton(
              icon: const Icon(Icons.location_on, color: Color(0xFF00D2FF)),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LocationPickerScreen(initialPosition: LatLng(-6.1754, 106.8272))),
                );
                if (result is LocationResult) {
                  setState(() {
                    _selectedCoordinates = result.coordinates;
                    _locationTextController.text = result.address;
                  });
                }
              },
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey[300]!)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF00D2FF))),
          ),
          validator: (val) => val == null || val.isEmpty ? 'Field ini wajib diisi' : null,
        ),
        if (_selectedCoordinates != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Koordinat: ${_selectedCoordinates!.latitude.toStringAsFixed(6)}, ${_selectedCoordinates!.longitude.toStringAsFixed(6)}',
              style: const TextStyle(fontSize: 12, color: Colors.green),
            ),
          ),
      ],
    );
  }

  Widget _buildImageUploadSection() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildImagePickerTile(
                'Upload Foto Utama',
                _coverImage,
                _pickCoverImage,
                isCover: true,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildImagePickerTile(
                'Upload Galeri',
                null,
                _pickGalleryImages,
                isCover: false,
              ),
            ),
          ],
        ),
        if (_galleryImages.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _galleryImages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _buildPreviewImage(_galleryImages[index]),
                        ),
                        Positioned(
                          right: 0,
                          top: 0,
                          child: GestureDetector(
                            onTap: () => setState(() => _galleryImages.removeAt(index)),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                              child: const Icon(Icons.close, size: 16, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPreviewImage(XFile file) {
    if (kIsWeb) {
      return Image.network(file.path, width: 100, height: 100, fit: BoxFit.cover);
    } else {
      return Image.file(File(file.path), width: 100, height: 100, fit: BoxFit.cover);
    }
  }

  Widget _buildImagePickerTile(String title, XFile? image, VoidCallback onTap, {required bool isCover}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A40))),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
            ),
            child: image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(14), 
                    child: kIsWeb 
                      ? Image.network(image.path, fit: BoxFit.cover, width: double.infinity)
                      : Image.file(File(image.path), fit: BoxFit.cover, width: double.infinity),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload_outlined, color: const Color(0xFF00D2FF), size: 36),
                      const SizedBox(height: 12),
                      Text(isCover ? 'Upload Foto' : 'Upload Galeri', style: TextStyle(fontSize: 13, color: Colors.grey[500], fontWeight: FontWeight.w500)),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F7FA),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: const [
          Icon(Icons.info_outline, color: Color(0xFF00ACC1)),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Status Laporan: Pending (Menunggu Verifikasi Admin)',
              style: TextStyle(fontSize: 13, color: Color(0xFF00838F), fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
