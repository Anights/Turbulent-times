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

    return Scaffold(
      appBar: AppBar(title: const Text('成就橱窗')),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: achievements.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: _AchievementProgressCard(),
            );
          }
          final achievement = achievements[index - 1];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < achievements.length ? 10 : 0,
            ),
            child: ListCard(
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
          );
        },
      ),
    );
  }
}

class _AchievementProgressCard extends StatelessWidget {
  const _AchievementProgressCard();

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final achievements = data.achievements;
    final done = achievements.where((a) => a.done).length;
    final progress = achievements.isEmpty
        ? 0.0
        : done / achievements.length;

    return ListCard(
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
                valueColor: const AlwaysStoppedAnimation<Color>(primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
