import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'screens/victim_screen.dart';
import 'screens/command_center_screen.dart';
import 'services/mesh_service.dart';
import 'services/offline_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Initialize Hive for offline storage
  await Hive.initFlutter();
  await Hive.openBox('aegis_offline_storage');

  // Initialize Mesh Service
  final meshService = MeshService();
  await meshService.initialize();

  runApp(AegisGridApp(meshService: meshService));
}

class AegisGridApp extends StatelessWidget {
  final MeshService meshService;

  const AegisGridApp({super.key, required this.meshService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<MeshService>.value(value: meshService),
        ChangeNotifierProvider(create: (_) => OfflineStorageService()),
      ],
      child: MaterialApp(
        title: 'Aegis-Grid',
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
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1A1A2E),
            elevation: 0,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        home: const ModeSelectorScreen(),
      ),
    );
  }
}

/// Selector screen to switch between Victim and Command Center views
class ModeSelectorScreen extends StatelessWidget {
  const ModeSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield_outlined,
              size: 80,
              color: Color(0xFF00E5FF),
            ),
            const SizedBox(height: 24),
            const Text(
              'AEGIS-GRID',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF00E5FF),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Decentralized Emergency Response',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 48),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VictimScreen()),
                );
              },
              child: const Text('VICTIM MODE'),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CommandCenterScreen()),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00E5FF),
                side: const BorderSide(color: Color(0xFF00E5FF)),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('COMMAND CENTER'),
            ),
          ],
        ),
      ),
    );
  }
}
