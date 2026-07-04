import 'package:flutter/material.dart';
import '../main.dart';
import '../models/projet.dart';

class ProfileSheet extends StatelessWidget {
  final Projet projet;
  final VoidCallback onCommunicate;

  const ProfileSheet({super.key, required this.projet, required this.onCommunicate});

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      );

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey))),
            Expanded(flex: 2, child: Text(value, style: const TextStyle(fontSize: 13))),
          ],
        ),
      );

  Widget _chips(List<String> items, Color color) => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: items
            .map((i) => Chip(
                  label: Text(i, style: const TextStyle(fontSize: 11)),
                  backgroundColor: color.withOpacity(.15),
                  side: BorderSide(color: color.withOpacity(.4)),
                ))
            .toList(),
      );

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollCtrl) => ListView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(18),
        children: [
          Text('Profil débloqué 🔓', style: TextStyle(color: Colors.green.shade600, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(projet.nom, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          if (projet.pitch != null) Text(projet.pitch!, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          _section('🚀 Projet — Détails complets'),
          if (projet.probleme != null) _row('Problème', projet.probleme!),
          if (projet.publicCible != null) _row('Cible', projet.publicCible!),
          _row('Stade', projet.stade),
          _row('Zone impact', projet.zoneImpact),
          _row('Budget', projet.budgetDispo),
          if (projet.modeleEco != null) _row('Modèle éco.', projet.modeleEco!),
          if (projet.secteurs.isNotEmpty) ...[_section('🏷️ Secteurs'), _chips(projet.secteurs, Colors.blue)],
          if (projet.typesPartenariat.isNotEmpty) ...[
            _section('🤝 Partenariat recherché'),
            _chips(projet.typesPartenariat, Colors.purple),
          ],
          if (projet.apports.isNotEmpty) ...[_section('💼 Apports attendus'), _chips(projet.apports, Colors.green)],
          if (projet.ressources.isNotEmpty) ...[_section('🛠️ Ressources'), _chips(projet.ressources, Colors.orange)],
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                brandGradient.colors[0].withOpacity(.15),
                brandGradient.colors[1].withOpacity(.15),
              ]),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🎯 Ce profil vous intéresse ?', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Payez 1 000 FCFA pour entrer en contact.', style: TextStyle(fontSize: 13)),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onCommunicate,
                    child: const Text('Communiquer — 1 000 FCFA'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
