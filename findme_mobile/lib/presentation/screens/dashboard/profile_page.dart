import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../../logic/cubits/navigation_cubit.dart';
import '../../../core/constants/app_constants.dart';
import '../auth/login_screen.dart';
import 'my_sightings_page.dart';
import 'edit_profile_screen.dart';
import '../auth/change_password_screen.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF00CCFF),
        body: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(context),
              _buildContent(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String name = "User";
        String username = "@user";
        String? avatarUrl;

        if (state is AuthAuthenticated) {
          name = state.user.name;
          username = "@${name.toLowerCase().replaceAll(' ', '')}";
          avatarUrl = state.user.avatarUrl ?? state.user.avatar; // Use avatarUrl (Gmail) or avatar
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.only(bottom: 30),
          decoration: const BoxDecoration(
            color: Color(0xFF00CCFF),
          ),
          child: Column(
            children: [
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  height: 30,
                  child: Stack(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('FindMe', style: TextStyle(color: Color(0x66000000), fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      const Align(
                        alignment: Alignment.center,
                        child: Text('Profil Saya', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            context.read<NavigationCubit>().setTab(0);
                          },
                          child: const Icon(Icons.shortcut, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen())),
                child: Stack(
                  children: [
                    Container(
                      width: 110, height: 110,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0A5A),
                        shape: BoxShape.circle,
                        image: avatarUrl != null && avatarUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(avatarUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: (avatarUrl == null || avatarUrl.isEmpty)
                          ? Center(
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                style: const TextStyle(color: Color(0xFF0055FF), fontSize: 45, fontWeight: FontWeight.bold),
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Text(
                name,
                style: const TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text(
                username,
                style: const TextStyle(color: Colors.black54, fontSize: 14),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        String email = "email@example.com";
        String phone = "-";
        int reportsCount = 0;
        int sightingsCount = 0;

        if (state is AuthAuthenticated) {
          email = state.user.email;
          phone = state.user.phoneNumber ?? "-";
          reportsCount = state.user.reportsCount ?? 0;
          sightingsCount = state.user.reportUpdatesCount ?? 0;
        }

        return Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Color(0xFFF4F7FA),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoCard([
                _buildInfoRow(Icons.email, email),
                const SizedBox(height: 16),
                _buildInfoRow(Icons.phone, phone, onTap: () {
                   Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen()));
                }),
              ]),
              const SizedBox(height: 20),
              _buildInfoCard([
                _buildMenuRow(Icons.assignment, 'Laporan Saya', '$reportsCount', onTap: () {
                  context.read<NavigationCubit>().setTab(3);
                }),
              ]),
              const SizedBox(height: 20),
              _buildInfoCard([
                _buildMenuRow(Icons.sync, 'Ubah Kata Sandi', '', onTap: () {
                  if (state is AuthAuthenticated && !state.user.hasPassword) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kamu belum punya password.')));
                  } else if (state is AuthAuthenticated) {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()));
                  }
                }),
                const SizedBox(height: 20),
                _buildMenuRow(Icons.notifications, 'Notifikasi', '2', onTap: () {
                  context.read<NavigationCubit>().setTab(1);
                }),
                const SizedBox(height: 20),
                _buildMenuRow(Icons.people, 'Ganti Akun', '', onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur Ganti Akun akan segera hadir.')));
                }),
              ]),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () => _showLogoutDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                  child: const Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 60), // Extra space for nav bar
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String value, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, color: Colors.black87, size: 22),
          const SizedBox(width: 20),
          Expanded(
            child: Text(value, style: const TextStyle(color: Color(0xFF1A1A40), fontWeight: FontWeight.w600, fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuRow(IconData icon, String title, String trailingText, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, color: Colors.black87, size: 22),
          const SizedBox(width: 20),
          Expanded(
            child: Text(title, style: const TextStyle(color: Color(0xFF1A1A40), fontWeight: FontWeight.w600, fontSize: 14)),
          ),
          if (trailingText.isNotEmpty)
            Text(trailingText, style: const TextStyle(color: Color(0xFF1A1A40), fontWeight: FontWeight.w800, fontSize: 14)),
        ],
      ),
    );
  }



  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(LogoutRequested());
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Akun', style: TextStyle(color: Colors.red)),
        content: const Text('Apakah Anda yakin ingin menghapus akun secara permanen? Semua data Anda akan hilang.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement delete account logic in AuthBloc
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permintaan hapus akun sedang diproses')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
