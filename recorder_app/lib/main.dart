import 'package:flutter/material.dart';
import 'features/record/record_screen.dart';
import 'features/recordings/recordings_list_screen.dart';
import 'features/recordings/recording_detail_screen.dart';
import 'features/categories/categories_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RecorderApp());
}

class RecorderApp extends StatelessWidget {
  const RecorderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '录音机',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const RecordingsListScreen(),
        '/record': (context) => const RecordScreen(),
        '/categories': (context) => const CategoriesScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == RecordingDetailScreen.routeName) {
          final args = settings.arguments as Map<String, dynamic>?;
          if (args != null) {
            return MaterialPageRoute(
              builder: (context) => RecordingDetailScreen(
                recordingId: args['recordingId'] as String,
              ),
            );
          }
        }
        return null;
      },
    );
  }
}
