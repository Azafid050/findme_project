import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/user_model.dart';
import '../../../logic/blocs/auth/auth_bloc.dart';
import '../../theme/app_theme.dart';
import 'otp_verification_screen.dart';
import '../../../core/constants/app_constants.dart';

class OtpSelectionScreen extends StatelessWidget {
  final User user;
  const OtpSelectionScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryColor,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthOtpSent) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OtpVerificationScreen(identifier: state.identifier),
              ),
            );
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: Column(
          children: [
            const SizedBox(height: 100),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(40),
                    topRight: Radius.circular(40),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '${user.name}. Is that you?',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    const Text('Please verify if it is you'),
                    const SizedBox(height: 30),
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: NetworkImage(
                        user.avatarUrl ?? (user.avatar != null 
                          ? '${AppConstants.storageUrl}/${user.avatar}' 
                          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(user.name)}&background=random')
                      ),
                    ),
                    const SizedBox(height: 50),
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        if (state is AuthLoading) return const CircularProgressIndicator();
                        return Column(
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                side: const BorderSide(color: Colors.grey),
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () {
                                context.read<AuthBloc>().add(OtpRequested(user.email, 'gmail'));
                              },
                              child: const Text('Send code to Gmail'),
                            ),
                            const SizedBox(height: 15),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                side: const BorderSide(color: Colors.grey),
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () {
                                if (user.phoneNumber != null) {
                                  // Gunakan EMAIL sebagai identifier unik agar tidak tertukar akun 
                                  // yang nomor HP-nya sama (seperti admin)
                                  context.read<AuthBloc>().add(OtpRequested(user.email, 'whatsapp'));
                                }
                              },
                              child: const Text('Send code to Phone Number'),
                            ),
                          ],
                        );
                      },
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(onPressed: () {}, child: const Text('Read our term & policy', style: TextStyle(color: Colors.grey, fontSize: 12))),
                        TextButton(onPressed: () {}, child: const Text('I need help', style: TextStyle(color: Colors.grey, fontSize: 12))),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
