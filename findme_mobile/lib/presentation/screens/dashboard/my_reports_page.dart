import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../logic/blocs/report/report_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../theme/app_theme.dart';
import 'report_detail_screen.dart';

class MyReportsPage extends StatefulWidget {
  const MyReportsPage({super.key});

  @override
  State<MyReportsPage> createState() => _MyReportsPageState();
}

class _MyReportsPageState extends State<MyReportsPage> {
  String _selectedStatus = 'Aktif'; // Aktif, Pending, Selesai
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMyReports();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchMyReports() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      String? apiStatus;
      if (_selectedStatus == 'Aktif') apiStatus = 'published';
      if (_selectedStatus == 'Pending') apiStatus = 'pending';
      if (_selectedStatus == 'Selesai') apiStatus = 'finished';

      context.read<ReportBloc>().add(FetchMyReports(
        token: authState.token,
        status: apiStatus,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      body: Column(
        children: [
          _buildHeader(),
          _buildFilterChips(),
          Expanded(child: _buildReportsList()),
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
                  child: Text('Data Laporan', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.grid_view, color: Colors.white),
                    onPressed: () {},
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
              onChanged: (val) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Cari Nama Laporan',
                border: InputBorder.none,
                icon: Icon(Icons.search, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['Aktif', 'Pending', 'Selesai'];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: filters.map((filter) {
          bool isSelected = _selectedStatus == filter;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: filter == filters.last ? 0 : 10),
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedStatus = filter);
                  _fetchMyReports();
                },
                child: Container(
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFE0E0E0) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected ? Colors.black87 : Colors.black54,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReportsList() {
    return BlocBuilder<ReportBloc, ReportState>(
      builder: (context, state) {
        if (state.isMyReportsLoading && state.myReports.isEmpty) return const Center(child: CircularProgressIndicator());
        
        // Filter laporan berdasarkan nama laporan
        final filteredReports = state.myReports.where((report) {
          return report.title.toLowerCase().contains(_searchController.text.toLowerCase());
        }).toList();

        if (filteredReports.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 60, color: Colors.grey[300]),
                const SizedBox(height: 10),
                Text(
                  _searchController.text.isEmpty ? 'Belum ada laporan' : 'Laporan tidak ditemukan', 
                  style: const TextStyle(color: Colors.grey)
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: filteredReports.length,
          padding: const EdgeInsets.only(top: 10, bottom: 20),
          itemBuilder: (context, index) {
            final report = filteredReports[index];
            return GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailScreen(report: report))),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundImage: NetworkImage(report.imageUrl ?? 'https://ui-avatars.com/api/?name=${report.title}'),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(report.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('${_timeAgo(report.createdAt)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(report.status),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Text(report.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _showDeleteConfirm(report.slug!),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(),
                    const Text('Membahas Laporan', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                    Text(report.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'published': return Colors.green;
      case 'pending': return Colors.orange;
      case 'finished': return Colors.blue;
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _timeAgo(DateTime? date) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays} Hari Yang Lalu';
    if (diff.inHours > 0) return '${diff.inHours} Jam Yang Lalu';
    return 'Baru Saja';
  }

  void _showDeleteConfirm(String slug) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: const Text('Tindakan ini tidak bisa dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthAuthenticated) {
                context.read<ReportBloc>().add(DeleteReportSubmitted(token: authState.token, slug: slug));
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
