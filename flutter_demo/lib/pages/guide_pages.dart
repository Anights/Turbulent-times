import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';

class GuideDetailPage extends StatelessWidget {
  const GuideDetailPage({super.key, required this.guide});

  final Guide guide;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('攻略')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            guide.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ink,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(guide.summary, style: const TextStyle(fontSize: 14, color: sub)),
          const SizedBox(height: 20),
          for (final paragraph in guide.body) ...[
            Text(
              paragraph,
              style: const TextStyle(
                fontSize: 15,
                height: 1.7,
                color: ink,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
