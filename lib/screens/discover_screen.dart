import 'package:flutter/material.dart';
import '../models/projet.dart';
import '../services/api_service.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final api = ApiService();
  final searchCtrl = TextEditingController();
  String activeCat = 'Toutes';
  List<Projet> results = [];
  bool loading = true;

  static const secteurs = [
    'Toutes', 'Agriculture', 'Technologie', 'Santé', 'Éducation', 'Fintech',
    'Énergie', 'Commerce', 'Transport', 'Artisanat', 'Tourisme',
  ];

  @override
  void initState() {
    super.initState();
    _rechercher();
  }

  Future<void> _rechercher() async {
    setState(() => loading = true);
    final data = await api.getProjets(
      secteur: activeCat == 'Toutes' ? null : activeCat,
      q: searchCtrl.text.trim().isEmpty ? null : searchCtrl.text.trim(),
    );
    setState(() {
      results = data.map((j) => Projet.fromJson(j)).toList();
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                hintText: 'Rechercher un secteur, projet, région...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onSubmitted: (_) => _rechercher(),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: secteurs.map((c) {
                final active = c == activeCat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c),
                    selected: active,
                    onSelected: (_) {
                      setState(() => activeCat = c);
                      _rechercher();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : results.isEmpty
                    ? const Center(child: Text('Aucun résultat'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: results.length,
                        itemBuilder: (_, i) {
                          final p = results[i];
                          return Card(
                            child: ListTile(
                              leading: Text(p.icone, style: const TextStyle(fontSize: 26)),
                              title: Text(p.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(p.pitch ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                              trailing: Text('❤️ ${p.likesCount}'),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
