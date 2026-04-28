import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/dashboard_screen.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Firebase service
  final firebaseService = FirebaseService();
  await firebaseService.initialize();

  runApp(AegisGridWeb(firebaseService: firebaseService));
}

class AegisGridWeb extends StatelessWidget {
  final FirebaseService firebaseService;

  const AegisGridWeb({super.key, required this.firebaseService});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => firebaseService,
      child: MaterialApp(
        title: 'Aegis-Grid Command Center',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          primaryColor: const Color(0xFF00E5FF),
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFF00E5FF),
            secondary: const Color(0xFFFF1744),
            surface: const Color(0xFF1A1A2E),
            background: const Color(0xFF0F0F1A),
          ),
          scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        ),
        home: const DashboardScreen(),
      ),
    );
  }
}
