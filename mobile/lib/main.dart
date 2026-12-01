import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.init();
  runApp(const ProviderScope(child: BrewWhileApp()));
}

class BrewWhileApp extends StatelessWidget {
  const BrewWhileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BrewWhile',
      debugShowCheckedModeBanner: false,
      theme: BrewTheme.dark(),
      routerConfig: appRouter,
    );
  }
}
