import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class AchievementPage extends StatelessWidget {
  const AchievementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final achievements = data.achievements;
    final done = achievements.where((a) => a.done).length;
    final progress = achievements.isEmpty
        ? 0.0
        : done / achievements.length;

    return Scaffold(
      appBar: AppBar(title: const Text('成就橱窗')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          ListCard(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$done / ${achievements.length} 已解锁',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: chipBg,
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(primary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, achievement) in achievements.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            ListCard(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      achievement.done
                          ? Icons.emoji_events
                          : Icons.emoji_events_outlined,
                      color: achievement.done ? achievementGold : sub,
                      size: 30,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            achievement.name,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: achievement.done ? ink : sub,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            achievement.desc,
                            style: const TextStyle(fontSize: 13, color: sub),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      achievement.done ? '已解锁' : '未解锁',
                      style: TextStyle(
                        fontSize: 12,
                        color: achievement.done ? achievementGold : sub,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
