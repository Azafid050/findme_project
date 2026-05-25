import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/blocs/report/report_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../../logic/blocs/inbox/inbox_bloc.dart';
import '../../../logic/cubits/navigation_cubit.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/category_item.dart';
import '../../widgets/report_card.dart';
import '../../widgets/report_grid_card.dart';
import 'report_detail_screen.dart';
import 'chat_screen.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _refreshData();
    // Fetch unread count on init
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<InboxBloc>().add(FetchUnreadCount(authState.token));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    context.read<ReportBloc>().add(FetchReports());
    context.read<ReportBloc>().add(FetchCategories());
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ReportBloc>().add(FetchReports(search: query, category: context.read<ReportBloc>().state.selectedCategory));
    });
  }

  @override
  Widget build(BuildContext context) {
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
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 24),
                _buildCategories(),
                const SizedBox(height: 24),
                _buildMainFeed(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: 260,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00E5FF), Color(0xFF00CCFF), Color(0xFF00B2FF)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    String name = "User";
                    String avatarUrl = 'https://ui-avatars.com/api/?name=User&background=random';
                    
                    if (state is AuthAuthenticated) {
                      name = state.user.name;
                      if (state.user.avatarUrl != null) {
                        avatarUrl = state.user.avatarUrl!;
                      } else if (state.user.avatar != null) {
                        avatarUrl = '${AppConstants.storageUrl}/${state.user.avatar}';
                      } else {
                        avatarUrl = 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(name)}&background=random';
                      }
                    }
                    
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 25,
                                backgroundImage: NetworkImage(avatarUrl),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hallo $name,',
                                      style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const Text(
                                      'Ingin Cari Barang, Orang, Atau Hewan?',
                                      style: TextStyle(color: Colors.black87, fontSize: 11),
                                      maxLines: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        BlocBuilder<InboxBloc, InboxState>(
                          builder: (context, inboxState) {
                            return Stack(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.notifications, color: Colors.black, size: 28),
                                  onPressed: () {
                                    context.read<NavigationCubit>().setTab(1); // Navigate to Inbox
                                  },
                                ),
                                if (inboxState.unreadCount > 0)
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
                      ],
                    );
                  },
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: 55,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Center(
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: Color(0xFF1A1A40), fontSize: 16, fontWeight: FontWeight.w600),
                        prefixIcon: Icon(Icons.search, color: Color(0xFF1A1A40)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Category Shortcut', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40))),
          const SizedBox(height: 16),
          BlocBuilder<ReportBloc, ReportState>(
            builder: (context, state) {
              if (state.isCategoriesLoading && state.categories.isEmpty) {
                return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
              }
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    CategoryItem(
                      title: 'All Items',
                      icon: Icons.grid_view_rounded,
                      isSelected: state.selectedCategory == null,
                      onTap: () {
                        context.read<ReportBloc>().add(FetchReports(search: _searchController.text));
                      },
                    ),
                    ...state.categories.map((cat) => CategoryItem(
                      title: cat.name,
                      icon: _getIconForCategory(cat.slug),
                      imageUrl: _getImageUrlForCategory(cat.slug),
                      isSelected: state.selectedCategory == cat.slug,
                      onTap: () {
                        context.read<ReportBloc>().add(FetchReports(category: cat.slug, search: _searchController.text));
                      },
                    )).toList(),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String? _getImageUrlForCategory(String slug) {
    String s = slug.toLowerCase();
    if (s.contains('person') || s.contains('orang')) {
      return 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&auto=format&fit=crop&q=80';
    }
    if (s.contains('animal') || s.contains('hewan')) {
      return 'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=150&auto=format&fit=crop&q=80';
    }
    if (s.contains('electronics') || s.contains('elektronik')) {
      return 'https://images.unsplash.com/photo-1526738549149-8e07eca6c147?w=150&auto=format&fit=crop&q=80';
    }
    if (s.contains('vehicle') || s.contains('kendaraan')) {
      return 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?w=150&auto=format&fit=crop&q=80';
    }
    return 'https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=150&auto=format&fit=crop&q=80';
  }

  IconData _getIconForCategory(String slug) {
    String s = slug.toLowerCase();
    if (s.contains('person') || s.contains('orang')) return Icons.person;
    if (s.contains('animal') || s.contains('hewan')) return Icons.pets;
    if (s.contains('electronics') || s.contains('elektronik')) return Icons.devices;
    if (s.contains('vehicle') || s.contains('kendaraan')) return Icons.directions_car;
    return Icons.category;
  }

  Widget _buildMainFeed() {
    final authState = context.read<AuthBloc>().state;
    int? currentUserId;
    if (authState is AuthAuthenticated) {
      currentUserId = authState.user.id;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BlocBuilder<ReportBloc, ReportState>(
                builder: (context, state) {
                  String title = 'Main Feed';
                  if (state.selectedCategory != null) {
                    final catName = state.categories.firstWhere(
                      (c) => c.slug == state.selectedCategory,
                      orElse: () => state.categories.first,
                    ).name;
                    title = 'Lost $catName';
                  }
                  return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A40)));
                },
              ),
              TextButton(onPressed: _refreshData, child: const Text('See All')),
            ],
          ),
          const SizedBox(height: 8),
          BlocBuilder<ReportBloc, ReportState>(
            builder: (context, state) {
              if (state.isReportsLoading && state.reports.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (state.reports.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text('Tidak ada laporan ditemukan', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                );
              }

              bool isAllItems = state.selectedCategory == null;

              if (isAllItems) {
                return Column(
                  children: state.reports.map((report) => ReportCard(
                    title: report.title,
                    location: report.lastSeenLocation,
                    time: _formatTime(report.createdAt),
                    status: report.type == 'lost' ? 'Hilang' : 'Ditemukan',
                    reportStatus: report.status,
                    imageUrl: report.imageUrl ?? 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(report.title)}&background=random',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ReportDetailScreen(report: report),
                        ),
                      );
                    },
                    onChatTap: () {
                      if (currentUserId != null && report.userId == currentUserId) {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => ReportDetailScreen(report: report)));
                      } else {
                        if (report.user != null) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(report: report, otherUser: report.user!)));
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data pembuat laporan tidak ditemukan.')));
                        }
                      }
                    },
                    onShareTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur share link akan segera hadir.')));
                    },
                  )).toList(),
                );
              } else {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.63,
                  ),
                  itemCount: state.reports.length,
                  itemBuilder: (context, index) {
                    final report = state.reports[index];
                    return ReportGridCard(
                      title: report.title,
                      location: report.lastSeenLocation,
                      time: _formatTime(report.createdAt),
                      status: report.type == 'lost' ? 'Hilang' : 'Ditemukan',
                      reportStatus: report.status,
                      imageUrl: report.imageUrl ?? 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(report.title)}&background=random',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReportDetailScreen(report: report),
                          ),
                        );
                      },
                      onChatTap: () {
                        if (currentUserId != null && report.userId == currentUserId) {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => ReportDetailScreen(report: report)));
                        } else {
                          if (report.user != null) {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => ChatScreen(report: report, otherUser: report.user!)));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data pembuat laporan tidak ditemukan.')));
                          }
                        }
                      },
                      onShareTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur share link akan segera hadir.')));
                      },
                    );
                  },
                );
              }
            },
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  String _formatTime(DateTime? date) {
    if (date == null) return "Baru saja";
    final diff = DateTime.now().difference(date);
    if (diff.inSeconds < 60) return "Baru saja";
    if (diff.inMinutes < 60) return "${diff.inMinutes} Menit Lalu";
    if (diff.inHours < 24) return "${diff.inHours} Jam Lalu";
    return "${diff.inDays} Hari Lalu";
  }
}
