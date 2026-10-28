import 'package:flutter/material.dart';

import '../widgets/hc_gradient_background.dart';

class PostRulesScreen extends StatelessWidget {
  const PostRulesScreen({super.key});

  @override
  Widget build(BuildContext context) => HCSoftBackground(child: Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(flexibleSpace: const HCBarBackground(), title: const Text('Posting Rules & Regulations')),
    body: ListView(padding: const EdgeInsets.all(20), children: const [
      Text('Help keep Hidden City useful, safe, and welcoming.', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      SizedBox(height: 18),
      _Rule('Share real discoveries', 'Post genuine local places, hidden gems, pop-ups, public art, food spots, and interesting sights. Be accurate about the location.'),
      _Rule('Only upload images you may share', 'Use photos you took or have permission to use. Do not upload stolen, copyrighted, or misleading images.'),
      _Rule('Respect privacy', 'Do not post private addresses, identifying documents, private conversations, or images of people in situations where they reasonably expect privacy. Ask permission when appropriate.'),
      _Rule('No harmful or illegal content', 'No threats, harassment, hate, sexual exploitation, graphic violence, illegal activity, or content encouraging harm.'),
      _Rule('No spam or deception', 'No scams, impersonation, repeated promotions, fake locations, or deliberately false information.'),
      _Rule('Respect places and communities', 'Do not encourage trespassing, vandalism, disturbing wildlife, or entering dangerous or restricted areas.'),
      _Rule('Moderation', 'Posts are submitted for review and may remain pending until approved. Hidden City may reject or remove content that breaks these rules. Repeated abuse may lead to account restrictions.'),
      SizedBox(height: 20),
      Text('By submitting a post, you confirm that the content follows these rules and that you have the right to share it.', style: TextStyle(fontWeight: FontWeight.w600)),
    ]),
  ));
}

class _Rule extends StatelessWidget {
  const _Rule(this.title, this.body);
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 5),
      Text(body),
    ]),
  );
}