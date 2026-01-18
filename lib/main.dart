import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/services/api_service.dart';
import 'core/services/permission_service.dart';
import 'core/services/media_service.dart';
import 'screens/notes_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => ApiService()),
        Provider(create: (_) => PermissionService()),
        Provider(create: (_) => MediaService()),
      ],
      child: MaterialApp(
        title: 'Mosaphone - Notes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const NotesListScreen(),
      ),
    );
  }
}
