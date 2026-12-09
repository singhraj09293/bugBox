import 'package:bug_box/core/di/injection.dart';
import 'package:bug_box/core/theme/app_theme.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_bloc.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_event.dart';
import 'package:bug_box/featues/auth/presentation/bloc/auth_state.dart';
import 'package:bug_box/featues/auth/presentation/login_screen.dart';
import 'package:bug_box/featues/export/presentation/bloc/export_bloc.dart';
import 'package:bug_box/featues/feedback/presentation/bloc/feedback_bloc.dart';
import 'package:bug_box/featues/feedback/presentation/user_detail_screen.dart';
import 'package:bug_box/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await GoogleSignIn.instance.initialize();
  setupDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()..add(AuthStarted())),
        BlocProvider(create: (_) => sl<FeedbackBloc>()),
        BlocProvider(create: (_) => sl<ExportBloc>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) => state is Authenticated
              ? const UserDetailsScreen()
              : const LoginScreen(),
        ),
      ),
    );
  }
}
