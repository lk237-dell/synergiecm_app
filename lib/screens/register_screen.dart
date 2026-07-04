import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/auth_provider.dart';

/// Formulaire d'inscription à 6/4/7 étapes selon le rôle choisi
/// (Porteur, Partenaire, ou Both), fidèle au RegisterForm du mockup JSX.
class RegisterScreen extends StatefulWidget {
  final VoidCallback onDone;
  const RegisterScreen({super.key, required this.onDone});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String? role; // porteur | partenaire | both
  int step = 0;
  bool charteAccept = false;

  final form = <String, dynamic>{
    'email': '', 'password': '', 'nom': '', 'prenom': '', 'tel': '', 'whatsapp': '',
    'ville': '', 'region': '', 'niveauEtudes': '', 'domaineFormation': '', 'linkedin': '',
    'projetNom': '', 'pitch': '', 'description': '', 'problemeResolu': '', 'publicCible': '',
    'stade': 'Idée', 'zoneImpact': 'Local', 'budgetDispo': 'Aucun', 'temps': 'Temps plein',
    'modeTravail': 'Hybride', 'modeleEco': '', 'messagePartenariat': '', 'objectifPart': '',
    'dureePrevue': '3 mois', 'typeProjetInt': '',
  };
  final competences = <String>[];
  final langues = <String>[];
  final secteurs = <String>[];
  final typePartenariat = <String>[];
  final secteursInt = <String>[];

  List<String> get steps {
    if (role == 'porteur') return ['Identité', 'Contact', 'Formation', 'Projet', 'Partenariat', 'Final'];
    if (role == 'partenaire') return ['Identité', 'Contact', 'Formation', 'Offre', 'Final'];
    if (role == 'both') {
      return ['Identité', 'Contact', 'Formation', 'Projet', 'Partenariat', 'Intérêts', 'Final'];
    }
    return [];
  }

  void _set(String key, dynamic value) => setState(() => form[key] = value);

  Future<void> _submit() async {
    final auth = context.read<AuthProvider>();
    final payload = {
      ...form,
      'role': role,
      'competences': competences,
      'langues': langues,
      'secteurs': secteurs,
      'typePartenariat': typePartenariat,
      'secteursInt': secteursInt,
      'charte_accepted': charteAccept,
    };
    final ok = await auth.register(payload);
    if (ok && mounted) widget.onDone();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(auth.error ?? 'Erreur inscription')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (role != null) ...[
                LinearProgressIndicator(value: (step + 1) / steps.length),
                const SizedBox(height: 6),
                Text('Étape ${step + 1}/${steps.length} — ${steps[step]}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 14),
              ],
              Expanded(child: SingleChildScrollView(child: _buildStep())),
              if (role != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() {
                            if (step == 0) {
                              role = null;
                            } else {
                              step--;
                            }
                          }),
                          child: const Text('← Précédent'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: step < steps.length - 1
                              ? () => setState(() => step++)
                              : (charteAccept ? _submit : null),
                          child: Text(step < steps.length - 1 ? 'Suivant →' : 'Créer mon profil 🚀'),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep() {
    if (role == null) return _roleSelector();
    final title = steps[step];
    switch (title) {
      case 'Identité':
        return _identite();
      case 'Contact':
        return _contact();
      case 'Formation':
        return _formation();
      case 'Projet':
        return _projet();
      case 'Partenariat':
      case 'Offre':
        return _partenariat();
      case 'Intérêts':
        return _interets();
      case 'Final':
        return _final_();
      default:
        return const SizedBox();
    }
  }

  Widget _roleSelector() {
    final options = [
      {'id': 'porteur', 'icon': '🚀', 'title': "J'ai un projet à présenter", 'desc': 'Associé, investisseur, mentor.'},
      {'id': 'partenaire', 'icon': '🤝', 'title': 'Je cherche un projet', 'desc': 'Investisseur, expert, mentor.'},
      {'id': 'both', 'icon': '⚡', 'title': 'Les deux à la fois', 'desc': 'Projet ET synergies.'},
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Quel est votre rôle ?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        for (final o in options)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Text(o['icon']!, style: const TextStyle(fontSize: 26)),
              title: Text(o['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(o['desc']!),
              onTap: () => setState(() {
                role = o['id'];
                step = 0;
              }),
            ),
          ),
      ],
    );
  }

  Widget _field(String label, String key, {bool obscure = false, TextInputType? type}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: ValueKey(key),              // ← corrige le bug de réutilisation d'état
      initialValue: form[key]?.toString(),
      obscureText: obscure,
      keyboardType: type,
      decoration: InputDecoration(labelText: label),
      onChanged: (v) => _set(key, v),
    ),
  );
}

  Widget _chips(String label, List<String> options, List<String> selected) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options.map((o) {
              final active = selected.contains(o);
              return FilterChip(
                label: Text(o),
                selected: active,
                onSelected: (_) => setState(() => active ? selected.remove(o) : selected.add(o)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _identite() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _field('Nom *', 'nom'),
        _field('Prénom *', 'prenom'),
      ]);

  Widget _contact() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _field('Email *', 'email', type: TextInputType.emailAddress),
        _field('Mot de passe *', 'password', obscure: true),
        _field('Téléphone', 'tel', type: TextInputType.phone),
        _field('WhatsApp', 'whatsapp', type: TextInputType.phone),
        _field('Ville', 'ville'),
        _field('Région', 'region'),
      ]);

  Widget _formation() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _field("Niveau d'études", 'niveauEtudes'),
        _field('Domaine de formation', 'domaineFormation'),
        _field('LinkedIn', 'linkedin'),
        _chips('Compétences', const [
          'Développement web', 'Marketing digital', 'Comptabilité', 'Gestion de projet',
          'Design graphique', 'Agriculture', 'Mécanique', 'Santé / Médecine', 'Droit', 'Finance', 'IA / Data',
        ], competences),
        _chips('Langues parlées', const [
          'Français', 'Anglais', 'Fulfulde', 'Bassa', 'Ewondo', 'Bamiléké', 'Haoussa', 'Espagnol', 'Arabe',
        ], langues),
      ]);

  Widget _projet() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _field('Nom du projet *', 'projetNom'),
        _field('Pitch (2-3 lignes)', 'pitch'),
        _field('Description complète', 'description'),
        _field('Problème résolu', 'problemeResolu'),
        _field('Public cible', 'publicCible'),
        _chips('Secteurs', const [
          'Agriculture', 'Technologie', 'Santé', 'Éducation', 'Fintech', 'Énergie',
          'Commerce', 'Transport', 'Artisanat', 'Tourisme',
        ], secteurs),
        _field('Modèle économique', 'modeleEco'),
      ]);

  Widget _partenariat() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _chips('Type de partenariat', const [
          'Associé', 'Investisseur', 'Mentor', 'Prestataire', 'Distributeur', 'Partenaire stratégique',
        ], typePartenariat),
        _field('Message de présentation', 'messagePartenariat'),
        _field('Objectif du partenariat', 'objectifPart'),
      ]);

  Widget _interets() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _chips('Secteurs qui vous intéressent', const [
          'Agriculture', 'Technologie', 'Santé', 'Éducation', 'Fintech', 'Énergie',
          'Commerce', 'Transport', 'Artisanat', 'Tourisme', 'Tous',
        ], secteursInt),
        _field('Type de projet recherché', 'typeProjetInt'),
      ]);

  Widget _final_() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: brandGradient.scale(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '🔐 Votre projet sera protégé par un horodatage blockchain à la publication de votre vidéo.',
              style: TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 14),
          CheckboxListTile(
            value: charteAccept,
            onChanged: (v) => setState(() => charteAccept = v ?? false),
            title: const Text(
              "J'accepte la charte d'utilisation, les conditions générales et la politique de confidentialité.",
              style: TextStyle(fontSize: 13),
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      );
}

extension on LinearGradient {
  LinearGradient scale(double opacity) => LinearGradient(
        begin: begin as Alignment,
        end: end as Alignment,
        colors: colors.map((c) => c.withOpacity(opacity)).toList(),
      );
}
