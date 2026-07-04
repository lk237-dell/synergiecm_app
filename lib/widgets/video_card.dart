import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/projet.dart';
import '../providers/auth_provider.dart';
import '../providers/feed_provider.dart';
import '../services/api_service.dart';
import 'pay_modal.dart';
import 'profile_sheet.dart';
import 'comments_panel.dart';
import 'share_panel.dart';

/// Une "vidéo" du feed = un Projet. Lecture vidéo désactivée pour les visiteurs
/// (visitorLock du mockup JSX). Boutons like / commentaires / partage / déblocage.
class VideoCard extends StatelessWidget {
  final Projet projet;
  const VideoCard({super.key, required this.projet});

  void _openPayUnlock(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => PayModal(
        type: 'unlock',
        projetId: projet.id,
        onSuccess: () {
          projet.unlockedByMe = true;
          _openProfileSheet(context);
        },
      ),
    );
  }

  void _openProfileSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ProfileSheet(
        projet: projet,
        onCommunicate: () {
          Navigator.pop(context);
          _openPayCommunicate(context);
        },
      ),
    );
  }

  void _openPayCommunicate(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => PayModal(
        type: 'communicate',
        projetId: projet.id,
        onSuccess: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Accès accordé — retrouvez la conversation dans "Matchs"')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Stack(
      fit: StackFit.expand,
      children: [
        // Fond dégradé représentant la miniature / vidéo
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1a472a), Color(0xFF2d6a4f), Color(0xFF52b788)],
            ),
          ),
          alignment: Alignment.center,
          child: Text(projet.icone, style: const TextStyle(fontSize: 96, color: Colors.white24)),
        ),

        // Verrou visiteur
        if (auth.isVisitor)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('🔒 Connectez-vous pour voir les vidéos'),
                  content: const Text('Les visiteurs ne peuvent pas lire les vidéos.'),
                  actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
                ),
              ),
              child: Container(color: Colors.black.withOpacity(.35)),
            ),
          ),

        // Actions latérales (like / commentaires / partage)
        Positioned(
          right: 12,
          bottom: 110,
          child: Column(
            children: [
              _ActionBtn(
                icon: projet.likedByMe ? Icons.favorite : Icons.favorite_border,
                color: projet.likedByMe ? Colors.redAccent : Colors.white,
                count: projet.likesCount,
                onTap: () => context.read<FeedProvider>().toggleLike(projet),
              ),
              const SizedBox(height: 18),
              _ActionBtn(
                icon: Icons.mode_comment_outlined,
                count: projet.commentsCount,
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => CommentsPanel(projetId: projet.id),
                ),
              ),
              const SizedBox(height: 18),
              _ActionBtn(
                icon: Icons.reply,
                count: projet.sharesCount,
                onTap: () async {
                  await showModalBottomSheet(
                    context: context,
                    builder: (_) => SharePanel(projet: projet),
                  );
                },
              ),
              const SizedBox(height: 18),
              _ActionBtn(
                icon: projet.unlockedByMe ? Icons.lock_open : Icons.lock_outline,
                count: 0,
                label: projet.unlockedByMe ? 'Débloqué' : 'Débloquer',
                onTap: () => projet.unlockedByMe
                    ? _openProfileSheet(context)
                    : _openPayUnlock(context),
              ),
            ],
          ),
        ),

        // Bandeau bas : auteur + titre + description
        Positioned(
          left: 16,
          right: 70,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(child: Text(projet.auteur?.nom.isNotEmpty == true ? projet.auteur!.nom[0] : '?')),
                  const SizedBox(width: 8),
                  Text(projet.auteur?.nom ?? '',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  if (projet.auteur?.verified == true)
                    const Padding(padding: EdgeInsets.only(left: 4), child: Icon(Icons.verified, size: 14, color: Colors.amber)),
                ],
              ),
              const SizedBox(height: 6),
              Text('${projet.nom} ${projet.protected ? "🔒" : ""}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
              const SizedBox(height: 4),
              if (projet.description != null)
                Text(projet.description!,
                    maxLines: 3, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  final String? label;
  final VoidCallback onTap;

  const _ActionBtn({required this.icon, required this.count, this.color = Colors.white, this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: Colors.white.withOpacity(.16), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 3),
          Text(label ?? '$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
