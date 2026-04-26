import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lightfood/providers/app_state_provider.dart';
import 'package:lightfood/screens/home_screen.dart';
import 'package:lightfood/services/storage_service.dart';
import 'package:lightfood/services/database_service.dart';
import 'package:lightfood/services/web_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final StorageService storageService;
  
  if (kIsWeb) {
    storageService = WebStorageService();
  } else {
    storageService = DatabaseService();
  }
  
  await storageService.initialize();
  
  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        ChangeNotifierProvider(
          create: (context) => AppStateProvider(
            storageService: storageService,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '轻食',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
