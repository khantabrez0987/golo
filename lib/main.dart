import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/app_config.dart';
import 'services/ai_service.dart';
import 'services/background_scheduler_service.dart';
import 'providers/content_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services with error handling
  try {
    await AppConfig.load();
  } catch (e) {
    // Continue even if config fails to load
  }
  
  try {
    await AIService.initialize();
  } catch (e) {
    // Continue even if AI service fails to initialize
  }
  
  try {
    await BackgroundSchedulerService.initialize();
  } catch (e) {
    // Continue even if background scheduler fails
  }
  
  runApp(const ViralContentApp());
}

class ViralContentApp extends StatelessWidget {
  const ViralContentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ContentProvider(),
      child: MaterialApp(
        title: 'Viral Content Generator',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.purple,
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
        home: const HomeScreen(),
      ),
    );
  }
}
