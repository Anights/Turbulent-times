import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/favorites.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'detail_pages.dart';
import 'guide_pages.dart';
import 'avoid_guide_page.dart';
import 'original_search_page.dart';
import 'map_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  // 筛选类别：全部、攻略、角色、技能、内功、装备、技艺、检索
  String _filterType = '全部';

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final favorites = FavoritesScope.of(context);

    final items = <(String, String, String, VoidCallback)>[];
    for (final id in favorites.ids) {
      final prefix = id.split(':').first;
      final key = id.split(':').last;
      switch (prefix) {
        case 'guide':
          final guide = data.guides.where((g) => g.id == key).firstOrNull;
          if (guide != null) {
            items.add((
              id,
              guide.title,
              '攻略',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => key == 'avoid-guide'
                      ? const AvoidGuidePage()
                      : GuideDetailPage(guide: guide),
                ),
              ),
            ));
          }
          break;
        case 'char':
          final character =
              data.characters.where((c) => c.id == key).firstOrNull;
          if (character != null) {
            items.add((
              id,
              character.name,
              '角色 · ${character.role}',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => CharacterDetailPage(character: character),
                ),
              ),
            ));
          }
          break;
        case 'skill':
          final skill = data.skills.where((s) => s.id == key).firstOrNull;
          if (skill != null) {
            items.add((
              id,
              skill.name,
              '技能 · ${skill.profession}',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => SkillDetailPage(skill: skill),
                ),
              ),
            ));
          }
          break;
        case 'neigong':
          final neigong =
              data.neigong.where((n) => n.id == key).firstOrNull;
          if (neigong != null) {
            items.add((
              id,
              neigong.name,
              '内功 · ${neigong.grade}',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => NeigongDetailPage(entry: neigong),
                ),
              ),
            ));
          }
          break;
        case 'equipment':
          final equipment =
              data.equipment.where((e) => e.id == key).firstOrNull;
          if (equipment != null) {
            items.add((
              id,
              equipment.name,
              '装备 · ${equipment.slot}',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => EquipmentDetailPage(entry: equipment),
                ),
              ),
            ));
          }
          break;
        case 'craft':
          final craft = data.crafts.where((c) => c.id == key).firstOrNull;
          if (craft != null) {
            items.add((
              id,
              craft.name,
              '技艺',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => CraftDetailPage(entry: craft),
                ),
              ),
            ));
          }
          break;
        case 'map':
          final entry = data.mapEntries.where((e) => e.id == key).firstOrNull;
          if (entry != null) {
            items.add((
              id,
              entry.name,
              '地图 · ${entry.map} · ${entry.type}',
              () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => MapDetailPage(entry: entry),
                ),
              ),
            ));
          }
          break;
        case 'entry':
          final entry = data.entries.where((e) => e.id == key).firstOrNull;
          if (entry != null) {
            final isTask = entry.title.contains('任务');
            items.add((
              id,
              entry.title,
              '攻略 · ${entry.tag}',
              () {
                // 任务类直接跳转到攻略页，并搜索当前任务主标题，
                // 确保用户看到的第一个是当前任务攻略。
                if (isTask) {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => OriginalSearchPage(initialQuery: entry.title),
                    ),
                  );
                } else {
                  Navigator.of(context).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const OriginalSearchPage(),
                    ),
                  );
                }
              },
            ));
          }
          break;
      }
    }
    items.sort((a, b) => b.$2.compareTo(a.$2));

    // 根据选中的类别过滤
    final filteredItems = _filterType == '全部'
        ? items
        : items
            .where((item) => item.$3.contains(_filterType))
            .toList();

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
              child: Row(
                children: [
                  const Text(
                    'FAVORITES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: sub,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filteredItems.length} 条',
                    style: const TextStyle(
                      fontSize: 13,
                      color: sub,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 2, 16, 2),
              child: Text(
                '我的收藏',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Text(
                '已收藏的攻略、原版资料和图鉴条目',
                style: TextStyle(
                  fontSize: 13,
                  color: sub,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('< ', style: TextStyle(fontSize: 13, color: primary)),
                    Text(
                      '返回主页',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  const SizedBox(
                    width: 40,
                    child: Text(
                      '分类',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimatedDropdown(
                      value: _filterType,
                      options: const [
                        '全部',
                        '攻略',
                        '角色',
                        '技能',
                        '内功',
                        '装备',
                        '技艺',
                        '地图',
                      ],
                      display: (v) => v,
                      onChanged: (v) => setState(() => _filterType = v),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filteredItems.isEmpty
                  ? const Center(
                      child: Text(
                        '还没有收藏，去攻略和图鉴里标记吧',
                        style: TextStyle(fontSize: 13, color: sub),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: filteredItems.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final (id, title, subtitle, onTap) = filteredItems[i];
                        return ListCard(
                          onTap: onTap,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: ink,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        subtitle,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: sub,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.favorite,
                                    color: primary,
                                    size: 22,
                                  ),
                                  tooltip: '取消收藏',
                                  onPressed: () =>
                                      FavoritesScope.of(context).toggle(id),
                                ),
                                // 收藏爱心右侧的右向箭头
                                const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 16,
                                  color: sub,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
