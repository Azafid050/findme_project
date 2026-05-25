import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/notification_service.dart';
import 'logic/blocs/auth/auth_bloc.dart';
import 'logic/blocs/report/report_bloc.dart';
import 'logic/blocs/inbox/inbox_bloc.dart';
import 'logic/cubits/navigation_cubit.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/report_repository.dart';
import 'data/repositories/inbox_repository.dart';
import 'presentation/screens/auth/welcome_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Firebase
  await Firebase.initializeApp();
  
  // Inisialisasi Notifikasi
  await NotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => ReportRepository()),
        RepositoryProvider(create: (context) => InboxRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: RepositoryProvider.of<AuthRepository>(context),
            )..add(CheckAuthStatus()),
          ),
          BlocProvider(
            create: (context) => ReportBloc(
              reportRepository: RepositoryProvider.of<ReportRepository>(context),
            ),
          ),
          BlocProvider(
            create: (context) => InboxBloc(
              inboxRepository: RepositoryProvider.of<InboxRepository>(context),
            ),
          ),
          BlocProvider(
            create: (context) => NavigationCubit(),
          ),
        ],
        child: MaterialApp(
          title: 'FindMe Mobile',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const WelcomeScreen(),
        ),
      ),
    );
  }
}
