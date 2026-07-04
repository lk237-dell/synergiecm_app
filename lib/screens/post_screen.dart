import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../main.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';

class PostScreen extends StatefulWidget {
  const PostScreen({super.key});

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  String? source; // youtube | galerie | camera
  final youtubeCtrl = TextEditingController();
  final nomCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  bool publishing = false;

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) setState(() => source = 'galerie');
  }

  Future<void> _recordVideo() async {
    final picker = ImagePicker();
    final file = await picker.pickVideo(source: ImageSource.camera);
    if (file != null) setState(() => source = 'camera');
  }

  Future<void> _publier() async {
    setState(() => publishing = true);
    try {
      await ApiService().publierProjet({
        'nom': nomCtrl.text.trim(),
        'description': descCtrl.text.trim(),
        'video_type': source ?? 'galerie',
        'video_url': source == 'youtube' ? youtubeCtrl.text.trim() : null,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🚀 Projet publié !')));
        setState(() {
          source = null;
          nomCtrl.clear();
          descCtrl.clear();
          youtubeCtrl.clear();
        });
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
    } finally {
      if (mounted) setState(() => publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (auth.isVisitor) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔒', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 10),
            const Text('Connectez-vous pour publier un projet'),
            const SizedBox(height: 14),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Créer un compte')),
          ],
        ),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 70, 18, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Publier un projet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 18),
            if (source == null) ...[
              _SourceCard(icon: Icons.link, title: 'Lien YouTube', subtitle: 'Collez un lien YouTube',
                  onTap: () => setState(() => source = 'youtube')),
              const SizedBox(height: 10),
              _SourceCard(icon: Icons.video_library_outlined, title: 'Depuis la galerie', subtitle: 'Sélectionnez une vidéo',
                  onTap: _pickVideo),
              const SizedBox(height: 10),
              _SourceCard(icon: Icons.videocam_outlined, title: 'Filmer maintenant', subtitle: 'Enregistrez directement',
                  onTap: _recordVideo),
            ] else ...[
              if (source == 'youtube')
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: youtubeCtrl,
                    decoration: const InputDecoration(labelText: 'https://youtube.com/watch?v=...'),
                  ),
                ),
              TextField(controller: nomCtrl, decoration: const InputDecoration(labelText: 'Titre du projet')),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => source = null),
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: publishing ? null : _publier,
                      child: Text(publishing ? '⏳...' : 'Publier 🚀'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SourceCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SourceCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 42, height: 42,
          decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    );
  }
}
