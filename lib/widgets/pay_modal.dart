import 'package:flutter/material.dart';
import '../main.dart';
import '../services/api_service.dart';

/// type: "unlock" (500 FCFA) ou "communicate" (1000 FCFA)
class PayModal extends StatefulWidget {
  final String type;
  final int projetId;
  final VoidCallback onSuccess;

  const PayModal({super.key, required this.type, required this.projetId, required this.onSuccess});

  @override
  State<PayModal> createState() => _PayModalState();
}

class _PayModalState extends State<PayModal> {
  final phoneCtrl = TextEditingController();
  String operateur = 'mtn';
  bool loading = false;
  String? error;

  int get montant => widget.type == 'unlock' ? 500 : 1000;
  String get titre => widget.type == 'unlock' ? '🔓 Débloquer le profil' : '💬 Communiquer';

  Future<void> _payer() async {
    if (phoneCtrl.text.trim().length < 9) {
      setState(() => error = 'Numéro invalide (format 6XXXXXXXX)');
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    final api = ApiService();
    try {
      final res = widget.type == 'unlock'
          ? await api.payerUnlock(widget.projetId, operateur, phoneCtrl.text.trim())
          : await api.payerCommunication(widget.projetId, operateur, phoneCtrl.text.trim());

      final paiementId = res['id'];
      // Polling simple en attendant le callback MTN/Orange (webhook côté Laravel)
      for (var i = 0; i < 15; i++) {
        await Future.delayed(const Duration(seconds: 2));
        final statut = await api.statutPaiement(paiementId);
        if (statut == 'success') {
          if (mounted) {
            Navigator.pop(context);
            widget.onSuccess();
          }
          return;
        }
        if (statut == 'failed') {
          setState(() => error = 'Paiement échoué. Réessayez.');
          break;
        }
      }
    } catch (e) {
      setState(() => error = 'Erreur réseau : $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20, right: 20, top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titre, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(widget.type == 'unlock'
              ? 'Accédez aux informations complètes du porteur de projet'
              : 'Payez pour accéder au canal de communication'),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(gradient: brandGradient, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: Text('$montant FCFA',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('MTN MoMo'),
                  selected: operateur == 'mtn',
                  onSelected: (_) => setState(() => operateur = 'mtn'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Text('Orange Money'),
                  selected: operateur == 'orange',
                  onSelected: (_) => setState(() => operateur = 'orange'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Numéro (6XXXXXXXX)', prefixIcon: Icon(Icons.phone)),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: loading ? null : _payer,
            child: loading
                ? const Text('⏳ Traitement...')
                : const Text('Payer maintenant'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
        ],
      ),
    );
  }
}
