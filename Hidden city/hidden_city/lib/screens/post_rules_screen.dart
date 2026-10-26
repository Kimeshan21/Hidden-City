import 'package:flutter/material.dart';

class PostRulesScreen extends StatelessWidget {
  const PostRulesScreen({super.key});

  static const routeName = '/post-rules';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Posting Rules & Regulations')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('Help keep Hidden City useful, safe, and welcoming.',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          SizedBox(height: 18),
          _Rule(title: 'Share real discoveries', body: 'Post genuine local places, hidden gems, pop-ups, public art, food spots, and interesting sights. Use the location detector and ensure your description names the place and explains its real-world location, such as the street, area, entrance, or nearby landmark.'),
          _Rule(title: 'Clear pedestrian access', body: 'Only submit places you have checked can be reached by a clear, lawful pedestrian route. Do not direct people through private property, restricted areas, dangerous crossings, construction zones, or unsafe paths. Automated map checks can detect nearby mapped paths but cannot guarantee that access is safe or open right now.'),
          _Rule(title: 'Only upload images you may share', body: 'Use photos you took or have permission to use. Do not upload stolen, copyrighted, or misleading images.'),
          _Rule(title: 'Respect privacy', body: 'Do not post private addresses, identifying documents, private conversations, or images of people in situations where they reasonably expect privacy. Ask permission when appropriate.'),
          _Rule(title: 'No harmful or illegal content', body: 'No threats, harassment, hate, sexual exploitation, graphic violence, illegal activity, or content encouraging harm.'),
          _Rule(title: 'No spam or deception', body: 'No scams, impersonation, repeated promotions, fake locations, or deliberately false information.'),
          _Rule(title: 'Respect places and communities', body: 'Do not encourage trespassing, vandalism, disturbing wildlife, or entering dangerous or restricted areas.'),
          _Rule(title: 'Moderation', body: 'Every post remains pending and hidden from the public feed and map until an administrator approves it. Administrators review the description, detected address, coordinates, image, and pedestrian-access confirmation. Rejected posts do not appear publicly.'),
          SizedBox(height: 20),
          Text('By submitting a post, you confirm that the content follows these rules and that you have the right to share it.',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.title, required this.body});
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
