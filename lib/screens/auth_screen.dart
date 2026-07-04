import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final emailCtrl = TextEditingController();
  final pwCtrl = TextEditingController();

  void _goHome() {
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(20)),
                  alignment: Alignment.center,
                  child: const Text('🤝', style: TextStyle(fontSize: 32)),
                ),
                const SizedBox(height: 12),
                const Text('SynergieCM', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
                const SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      children: [
                        TextField(
                          controller: emailCtrl,
                          decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: pwCtrl,
                          obscureText: true,
                          decoration:
                              const InputDecoration(labelText: 'Mot de passe', prefixIcon: Icon(Icons.lock_outline)),
                        ),
                        const SizedBox(height: 16),
                        if (auth.error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Text(auth.error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: auth.loading
                                ? null
                                : () async {
                                    final ok = await auth.login(emailCtrl.text.trim(), pwCtrl.text);
                                    if (ok && mounted) _goHome();
                                  },
                            child: auth.loading
                                ? const SizedBox(
                                    height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Text('Connexion →'),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.visibility_outlined),
                            label: const Text('Continuer en visiteur'),
                            onPressed: () {
                              context.read<AuthProvider>().continuerCommeVisiteur();
                              _goHome();
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => RegisterScreen(onDone: _goHome)),
                            );
                          },
                          child: const Text("Pas encore de compte ? S'inscrire"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
