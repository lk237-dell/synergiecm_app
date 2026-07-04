import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../models/match_model.dart';
import '../providers/auth_provider.dart';
import '../providers/matches_provider.dart';

class ChatScreen extends StatefulWidget {
  final MatchModel match;
  const ChatScreen({super.key, required this.match});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final inputCtrl = TextEditingController();
  final scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MatchesProvider>().chargerMessages(widget.match.id);
    });
  }

  Future<void> _envoyer() async {
    if (inputCtrl.text.trim().isEmpty) return;
    await context.read<MatchesProvider>().envoyer(widget.match.id, inputCtrl.text.trim());
    inputCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final myId = context.watch<AuthProvider>().profil?.id;
    final messages = context.watch<MatchesProvider>().messagesParMatch[widget.match.id] ?? [];

    return Scaffold(
      appBar: AppBar(title: Text(widget.match.projet?.nom ?? 'Conversation')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(14),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                final mine = m.expediteurId == myId;
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                    decoration: BoxDecoration(
                      gradient: mine ? brandGradient : null,
                      color: mine ? null : Colors.grey.withOpacity(.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.texte, style: TextStyle(color: mine ? Colors.white : null)),
                        Text(m.heure, style: TextStyle(fontSize: 10, color: mine ? Colors.white70 : Colors.grey)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputCtrl,
                      decoration: const InputDecoration(hintText: 'Écrire un message...'),
                      onSubmitted: (_) => _envoyer(),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send), onPressed: _envoyer),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
