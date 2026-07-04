import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/feed_provider.dart';
import 'providers/matches_provider.dart';
import 'screens/splash_screen.dart';
import 'package:flutter/gestures.dart';



void main() {
  runApp(const SynergieCMApp());
}

/// Autorise le "swipe" à la souris (Chrome/Windows) en plus du tactile.
/// Sans ça, le PageView du feed ne défile qu'au doigt (mobile/tablette),
/// et rien ne se passe quand on essaie de faire défiler avec la souris.
class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class SynergieCMApp extends StatelessWidget {
  const SynergieCMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => FeedProvider()),
        ChangeNotifierProvider(create: (_) => MatchesProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'SynergieCM',
            debugShowCheckedModeBanner: false,
            scrollBehavior: AppScrollBehavior(),
            theme: _lightTheme,
            darkTheme: _darkTheme,
            themeMode: settings.isDark ? ThemeMode.dark : ThemeMode.light,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

final _lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: const Color(0xFFF0F4FF),
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF59E0B), brightness: Brightness.light),
  useMaterial3: true,
);

final _darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF060606),
  colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFF59E0B), brightness: Brightness.dark),
  useMaterial3: true,
);

/// Dégradé de marque SynergieCM (orange → rouge), utilisé partout (boutons, logo, FAB "+").
const brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
);

