import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/api_config.dart';
import 'core/theme/app_theme.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/main_shell.dart';
import 'providers/app_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: AbizarApiConfig.supabaseUrl,
    publishableKey: AbizarApiConfig.supabaseAnonKey,
  );

  runApp(const AbizarAbsensiApp());
}

class AbizarAbsensiApp extends StatelessWidget {
  const AbizarAbsensiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'ABIZAR Absensi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.select<AppProvider, bool>(
      (p) => p.isAuthenticated,
    );
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: isAuthenticated
          ? const MainShell(key: ValueKey('main'))
          : const LoginScreen(key: ValueKey('login')),
    );
  }
}
