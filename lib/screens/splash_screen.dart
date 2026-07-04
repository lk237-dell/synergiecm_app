import 'package:flutter/material.dart';
import '../main.dart';
import 'auth_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AuthScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF060606),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(26)),
              alignment: Alignment.center,
              child: const Text('🤝', style: TextStyle(fontSize: 42)),
            ),
            const SizedBox(height: 18),
            ShaderMask(
              shaderCallback: (bounds) => brandGradient.createShader(bounds),
              child: const Text('SynergieCM',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Colors.white)),
            ),
            const SizedBox(height: 8),
            const Text('La plateforme des porteurs de projets du Cameroun',
                style: TextStyle(color: Colors.white38, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
