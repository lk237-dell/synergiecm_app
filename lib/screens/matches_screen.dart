import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/matches_provider.dart';
import 'chat_screen.dart';

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.read<AuthProvider>().isVisitor) {
        context.read<MatchesProvider>().charger();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final matches = context.watch<MatchesProvider>();

    if (auth.isVisitor) {
      return const Center(child: Text('Connectez-vous pour voir vos matchs et messages.'));
    }
    if (matches.loading) return const Center(child: CircularProgressIndicator());
    if (matches.matchs.isEmpty) {
      return const Center(child: Text('Aucun match pour le moment 💞'));
    }

    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 60, 12, 12),
        itemCount: matches.matchs.length,
        itemBuilder: (_, i) {
          final m = matches.matchs[i];
          return Card(
            child: ListTile(
              leading: Text(m.projet?.icone ?? '🚀', style: const TextStyle(fontSize: 24)),
              title: Text(m.projet?.nom ?? 'Projet', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(m.statut == 'actif' ? 'Conversation active' : 'En attente'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(match: m))),
            ),
          );
        },
      ),
    );
  }
}
