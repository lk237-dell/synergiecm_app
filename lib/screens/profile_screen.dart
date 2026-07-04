import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/auth_provider.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isVisitor) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('👤', style: TextStyle(fontSize: 54)),
            const SizedBox(height: 10),
            const Text('Connectez-vous pour voir votre profil'),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              ),
              child: const Text('Créer un compte'),
            ),
          ],
        ),
      );
    }

    final profil = auth.profil!;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 70, 18, 24),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 76, height: 76,
                  decoration: BoxDecoration(gradient: brandGradient, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    profil.nomComplet.isNotEmpty ? profil.nomComplet[0] : '?',
                    style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                Text(profil.nomComplet, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(profil.handle ?? '', style: const TextStyle(color: Colors.grey)),
                if (profil.isVerified)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(.15), borderRadius: BorderRadius.circular(20)),
                    child: const Text('✅ Identité vérifiée', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('Email', profil.email),
                  _infoRow('Rôle', profil.role),
                  _infoRow('Téléphone', profil.telephone ?? '—'),
                  _infoRow('Ville', '${profil.ville ?? "—"}, ${profil.region ?? ""}'),
                  _infoRow('Formation', profil.niveauEtudes ?? '—'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13))),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );
}
