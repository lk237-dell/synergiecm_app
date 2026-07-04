import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/projet.dart';
import '../services/api_service.dart';

class SharePanel extends StatelessWidget {
  final Projet projet;
  const SharePanel({super.key, required this.projet});

  @override
  Widget build(BuildContext context) {
    final link = 'https://synergiecm.cm/projet/${projet.id}';
    final api = ApiService();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Partager "${projet.nom}"', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Copier le lien'),
              onTap: () async {
                await api.partager(projet.id, 'lien');
                if (context.mounted) Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Partager sur WhatsApp'),
              onTap: () async {
                await api.partager(projet.id, 'whatsapp');
                final msg = Uri.encodeComponent('🤝 Découvrez ce projet sur SynergieCM : "${projet.nom}" — $link');
                await launchUrl(Uri.parse('https://wa.me/?text=$msg'), mode: LaunchMode.externalApplication);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
