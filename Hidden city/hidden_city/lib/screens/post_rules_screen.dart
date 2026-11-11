import 'package:flutter/material.dart';

import '../widgets/hc_gradient_background.dart';

class PostRulesScreen extends StatelessWidget {
  const PostRulesScreen({super.key});

  @override
  Widget build(BuildContext context) => HCSoftBackground(child: Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(flexibleSpace: const HCBarBackground(), title: const Text('Posting Rules & Regulations')),
    body: ListView(padding: const EdgeInsets.all(20), children: const [
      Text('Help keep Hidden City useful, safe, and welcoming.', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, height: 1.3, color: Color(0xFF073B45))),
      SizedBox(height: 18),
      _Rule('Share real discoveries', 'Post genuine local places, hidden gems, pop-ups, public art, food spots, and interesting sights. Be accurate about the location.'),
      _Rule('Only upload images you may share', 'Use photos you took or have permission to use. Do not upload stolen, copyrighted, or misleading images.'),
      _Rule('Respect privacy', 'Do not post private addresses, identifying documents, private conversations, or images of people in situations where they reasonably expect privacy. Ask permission when appropriate.'),
      _Rule('No harmful or illegal content', 'No threats, harassment, hate, sexual exploitation, graphic violence, illegal activity, or content encouraging harm.'),
      _Rule('No spam or deception', 'No scams, impersonation, repeated promotions, fake locations, or deliberately false information.'),
      _Rule('Respect places and communities', 'Do not encourage trespassing, vandalism, disturbing wildlife, or entering dangerous or restricted areas.'),
      _Rule('Moderation', 'Posts are submitted for review and may remain pending until approved. Hidden City may reject or remove content that breaks these rules. Repeated abuse may lead to account restrictions.'),
      SizedBox(height: 20),
      Text('By submitting a post, you confirm that the content follows these rules and that you have the right to share it.', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.45, color: Color(0xFF073B45))),
    ]),
  ));
}

class _Rule extends StatelessWidget {
  const _Rule(this.title, this.body);
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFF8FD3C4), width: 1.5),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF073B45))),
      const SizedBox(height: 6),
      Text(body, style: const TextStyle(fontSize: 16.5, height: 1.5, color: Color(0xFF1A2F36))),
    ]),
  );
}