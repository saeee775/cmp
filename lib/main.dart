import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'core/palette.dart';
import 'state/cirq_state.dart';
import 'screens/shell_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/product_detail_screen.dart';
import 'services/auth_service.dart';
import 'services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase & Auth
  await SupabaseService.init();
  await AuthService().init();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(
    ChangeNotifierProvider(create: (_) => CirqState(), child: const CirqApp()),
  );
}

// ╔══════════════════════════════════════════════════════════════╗
// ║  ROUTER CONFIGURATION                                         ║
// ╚══════════════════════════════════════════════════════════════╝

final _router = GoRouter(
  initialLocation: '/',
  refreshListenable: AuthService(),
  redirect: (context, state) {
    final auth = AuthService();
    final isLoggingIn = state.matchedLocation == '/onboarding';

    if (!auth.isAuthenticated) {
      return isLoggingIn ? null : '/onboarding';
    }

    if (isLoggingIn) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const ShellScreen()),
    GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
  ],
);

class CirqApp extends StatelessWidget {
  const CirqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Cirq',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: kOrange,
          brightness: Brightness.dark,
          surface: kSurface,
        ),
      ),
    );
  }
}
