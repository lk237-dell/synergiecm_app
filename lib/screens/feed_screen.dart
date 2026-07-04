import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/feed_provider.dart';
import '../widgets/video_card.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<FeedProvider>().charger());
  }

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedProvider>();

    if (feed.loading && feed.projets.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (feed.projets.isEmpty) {
      return const Center(child: Text('Aucun projet pour le moment.'));
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: feed.projets.length,
      itemBuilder: (context, i) => VideoCard(projet: feed.projets[i]),
    );
  }
}
