import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../../logic/cubits/navigation_cubit.dart';
import 'dashboard_page.dart';
import 'create_report_screen.dart';
import 'profile_page.dart';
import 'inbox_page.dart';
import 'my_reports_page.dart';
import '../../../logic/blocs/inbox/inbox_bloc.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Timer? _unreadTimer;

  final List<Widget> _pages = [
    const DashboardPage(),
    const InboxPage(),
    const SizedBox.shrink(), // Placeholder for Create Report (index 2)
    const MyReportsPage(),
    const ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _startUnreadTimer();
  }

  void _startUnreadTimer() {
    _unreadTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      final authState = context.read<AuthBloc>().state;
      if (authState is AuthAuthenticated) {
        context.read<InboxBloc>().add(FetchUnreadCount(authState.token));
      }
    });
  }

  @override
  void dispose() {
    _unreadTimer?.cancel();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreateReportScreen()),
      );
      return;
    }
    context.read<NavigationCubit>().setTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, selectedIndex) {
        return Scaffold(
          body: IndexedStack(
            index: selectedIndex == 2 ? 0 : selectedIndex,
            children: _pages,
          ),
          bottomNavigationBar: BottomAppBar(
            shape: const CircularNotchedRectangle(),
            notchMargin: 8,
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavItem(0, Icons.home_rounded, 'Home', selectedIndex),
                  _buildNavItem(1, Icons.chat_bubble_rounded, 'Inbox', selectedIndex),
                  const SizedBox(width: 40), // Space for FAB
                  _buildNavItem(3, Icons.assignment_rounded, 'Laporanku', selectedIndex),
                  _buildNavItem(4, Icons.person_rounded, 'Profile', selectedIndex),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              _onItemTapped(2);
            },
            backgroundColor: const Color(0xFF00CCFF),
            elevation: 4,
            child: const Icon(Icons.add, color: Colors.white, size: 30),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        );
      },
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label, int selectedIndex) {
    bool isSelected = selectedIndex == index;
    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: BlocBuilder<InboxBloc, InboxState>(
        builder: (context, inboxState) {
          return SizedBox(
            width: 60,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    Icon(
                      icon,
                      color: isSelected ? const Color(0xFF00CCFF) : Colors.grey,
                      size: 26,
                    ),
                    if (index == 1 && inboxState.unreadCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? const Color(0xFF00CCFF) : Colors.grey,
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
