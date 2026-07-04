import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  static const langues = [
    {'code': 'fr', 'label': 'Français 🇫🇷'},
    {'code': 'en', 'label': 'English 🇬🇧'},
    {'code': 'es', 'label': 'Español 🇪🇸'},
    {'code': 'de', 'label': 'Deutsch 🇩🇪'},
    {'code': 'zh', 'label': '中文 🇨🇳'},
  ];

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('⚙️ Paramètres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 18),
            const Text('🎨 Thème', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => settings.setDark(false),
                    style: OutlinedButton.styleFrom(
                        backgroundColor: !settings.isDark ? Colors.orange.withOpacity(.15) : null),
                    child: const Text('☀️ Clair'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => settings.setDark(true),
                    style: OutlinedButton.styleFrom(
                        backgroundColor: settings.isDark ? Colors.orange.withOpacity(.15) : null),
                    child: const Text('🌙 Sombre'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('🌍 Langue', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 6),
            ...langues.map((l) => RadioListTile<String>(
                  value: l['code']!,
                  groupValue: settings.lang,
                  title: Text(l['label']!),
                  onChanged: (v) => settings.setLang(v!),
                )),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(.1), borderRadius: BorderRadius.circular(12)),
              child: const Text(
                '🔐 Protection IP\n• Filigrane numérique\n• Horodatage blockchain\n'
                '• Certificat propriété\n• NDA électronique\n• Paiement = filtre sérieux',
                style: TextStyle(fontSize: 12, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
