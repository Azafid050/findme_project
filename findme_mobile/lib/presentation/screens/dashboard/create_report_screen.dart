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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Buat Laporan Baru'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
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
            // Langsung balik ke dashboard
            Navigator.of(context).pop();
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
                _buildSectionHeader('Info Utama'),
                const SizedBox(height: 16),
                _buildCategorySelector(),
                const SizedBox(height: 20),
                _buildTypeSelector(),
                const SizedBox(height: 20),
                _buildTextField('Judul Laporan *', _titleController, 'Contoh: Dompet Kulit Coklat merk Eiger'),
                const SizedBox(height: 30),
                _buildSectionHeader('Deskripsi & Lokasi'),
                const SizedBox(height: 16),
                _buildTextField('Deskripsi Lengkap *', _descController, 'Ciri-ciri detail...', maxLines: 4),
                const SizedBox(height: 20),
                _buildLocationPicker(),
                const SizedBox(height: 30),
                _buildSectionHeader('Foto-Foto'),
                const SizedBox(height: 16),
                _buildImageUploadSection(),
                const SizedBox(height: 30),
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
                          backgroundColor: AppTheme.secondaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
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
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40)),
    );
  }

  Widget _buildCategorySelector() {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        final categories = state.categories;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kategori Laporan *', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (state.isCategoriesLoading && categories.isEmpty)
              const Center(child: CircularProgressIndicator())
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((cat) {
                    bool isSelected = _selectedCategoryId == cat.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: ChoiceChip(
                        label: Text(cat.name),
                        selected: isSelected,
                        onSelected: (val) => setState(() => _selectedCategoryId = cat.id),
                        selectedColor: const Color(0xFFE0F7FA),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: isSelected ? const Color(0xFF00CCFF) : Colors.grey[300]!)),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Tipe Laporan *', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _type = 'lost'),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: _type == 'lost' ? Colors.red[50] : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _type == 'lost' ? Colors.red : Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.report_problem, color: _type == 'lost' ? Colors.red : Colors.grey),
                      const SizedBox(height: 8),
                      Text('Hilang', style: TextStyle(fontWeight: FontWeight.bold, color: _type == 'lost' ? Colors.red : Colors.grey)),
                      const Text('(Lost)', style: TextStyle(fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _type = 'found'),
                child: Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: _type == 'found' ? Colors.green[50] : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: _type == 'found' ? Colors.green : Colors.grey[300]!),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: _type == 'found' ? Colors.green : Colors.grey),
                      const SizedBox(height: 8),
                      Text('Ditemukan', style: TextStyle(fontWeight: FontWeight.bold, color: _type == 'found' ? Colors.green : Colors.grey)),
                      const Text('(Found)', style: TextStyle(fontSize: 10, color: Colors.grey)),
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
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey[300]!)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey[300]!)),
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
        const Text('Lokasi Terakhir *', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _locationTextController,
          decoration: InputDecoration(
            hintText: 'Nama Jalan, Gedung, dsb...',
            suffixIcon: IconButton(
              icon: const Icon(Icons.location_on, color: Color(0xFF00CCFF)),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LocationPickerScreen(initialPosition: LatLng(-6.1754, 106.8272))), // Jakarta default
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
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.grey[300]!)),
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
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid),
            ),
            child: image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15), 
                    child: kIsWeb 
                      ? Image.network(image.path, fit: BoxFit.cover, width: double.infinity)
                      : Image.file(File(image.path), fit: BoxFit.cover, width: double.infinity),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined, color: Colors.grey[600]),
                      const SizedBox(height: 4),
                      Text(isCover ? 'Upload Cover' : 'Tambah Foto', style: TextStyle(fontSize: 10, color: Colors.grey[600])),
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
      decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(15)),
      child: Row(
        children: const [
          Icon(Icons.info_outline, color: Colors.blue),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Status Laporan: Pending (Menunggu Verifikasi Admin)',
              style: TextStyle(fontSize: 14, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }
}
