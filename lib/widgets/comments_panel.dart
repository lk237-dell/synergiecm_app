import 'package:flutter/material.dart';
import '../models/commentaire.dart';
import '../services/api_service.dart';

class CommentsPanel extends StatefulWidget {
  final int projetId;
  const CommentsPanel({super.key, required this.projetId});

  @override
  State<CommentsPanel> createState() => _CommentsPanelState();
}

class _CommentsPanelState extends State<CommentsPanel> {
  final api = ApiService();
  final inputCtrl = TextEditingController();
  List<Commentaire> comments = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final data = await api.getCommentaires(widget.projetId);
    setState(() {
      comments = data.map((j) => Commentaire.fromJson(j)).toList();
      loading = false;
    });
  }

  Future<void> _envoyer() async {
    if (inputCtrl.text.trim().isEmpty) return;
    final res = await api.ajouterCommentaire(widget.projetId, inputCtrl.text.trim());
    setState(() {
      comments.add(Commentaire.fromJson(res));
      inputCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollCtrl) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Text('💬 Commentaires (${comments.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const Divider(height: 1),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(14),
                    itemCount: comments.length,
                    itemBuilder: (_, i) {
                      final c = comments[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(child: Text(c.auteur.isNotEmpty ? c.auteur[0] : '?')),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c.auteur, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 2),
                                  Text(c.texte, style: const TextStyle(fontSize: 13)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputCtrl,
                      decoration: const InputDecoration(hintText: 'Ajouter un commentaire...'),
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
