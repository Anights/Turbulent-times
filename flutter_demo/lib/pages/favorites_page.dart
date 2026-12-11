import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/favorites.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'detail_pages.dart';
import 'guide_pages.dart';
import 'original_search_page.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final favorites = FavoritesScope.of(context);

    final items = <(String, String, VoidCallback)>[];
    for (final id in favorites.ids) {
      final prefix = id.split(':').first;
      final key = id.split(':').last;
      switch (prefix) {
        case 'guide':
          final guide = data.guides.where((g) => g.id == key).firstOrNull;
          if (guide != null) {
            items.add((
              guide.title,
              '攻略',
              () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuideDetailPage(guide: guide),
                    ),
                  ),
            ));
          }
        case 'char':
          final character =
              data.characters.where((c) => c.id == key).firstOrNull;
          if (character != null) {
            items.add((
              character.name,
              '角色 · ${character.role}',
              () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CharacterDetailPage(character: character),
                    ),
                  ),
            ));
          }
        case 'skill':
          final skill = data.skills.where((s) => s.id == key).firstOrNull;
          if (skill != null) {
            items.add((
              skill.name,
              '技能 · ${skill.profession}',
              () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SkillDetailPage(skill: skill),
                    ),
                  ),
            ));
          }
        case 'entry':
          final entry = data.entries.where((e) => e.id == key).firstOrNull;
          if (entry != null) {
            items.add((
              entry.title,
              '检索 · ${entry.tag}',
              () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const OriginalSearchPage(),
                    ),
                  ),
            ));
          }
      }
    }
    items.sort((a, b) => a.$2.compareTo(b.$2));

    return Scaffold(
      appBar: AppBar(title: const Text('我的收藏')),
      body: items.isEmpty
          ? const Center(
              child: Text(
                '还没有收藏，去攻略和图鉴里标记吧',
                style: TextStyle(fontSize: 14, color: sub),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                for (final (i, item) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  ListCard(
                    onTap: item.$3,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.$1,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: ink,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.$2,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: sub,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: sub),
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
