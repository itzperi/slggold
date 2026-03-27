import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    // Ignore dot env missing
  }

  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? 'https://rrnpluwljztqgvmyctup.supabase.co';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJybnBsdXdsanp0cWd2bXljdHVwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM5MjE4NTUsImV4cCI6MjA4OTQ5Nzg1NX0.TohS2QEKOj14UdR43mew-94KxP9_ziWaz2Qko109n3M';
  
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const ProviderScope(child: SlgGoldsApp()));
}

class SlgGoldsApp extends StatelessWidget {
  const SlgGoldsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'SLG Golds',
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
