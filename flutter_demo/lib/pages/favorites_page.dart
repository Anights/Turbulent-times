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
  const FavoritesPage({super.key, required this.onOpenCompendium});

  final void Function(String category, {String? expandId}) onOpenCompendium;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _BackArrow extends StatelessWidget {
  const _BackArrow();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(14, 24),
      painter: _BackArrowPainter(),
    );
  }
}

class _BackArrowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.butt;
    final h = size.height;
    final midY = h / 2;
    final path = Path()
      ..moveTo(size.width - 1, 4)
      ..lineTo(1, midY)
      ..lineTo(size.width - 1, h - 4);
    canvas.drawPath(path, paint..strokeJoin = StrokeJoin.miter);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FavoriteItem {
  const _FavoriteItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.filterValue,
    required this.onTap,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String filterValue;
  final VoidCallback onTap;
}

class _FavoritesPageState extends State<FavoritesPage> {
  String _filterType = '全部';
  String _subFilter = '';

  List<String> _categoriesOf(AppData data) {
    return data.filterOptions['我的收藏']?.categories ?? const <String>[];
  }

  List<String> _subOptionsOf(AppData data, String category) {
    switch (category) {
      case '角色':
        return [
          '全部流派',
          ...?data.filterOptions['角色']?.professions,
        ];
      case '武学':
        return [
          '全部流派',
          ...?data.filterOptions['武学']?.professions,
        ];
      case '内功':
        return [
          '全部品级',
          ...?data.filterOptions['内功']?.grades,
        ];
      case '装备':
        return [
          '全部部位',
          ...?data.filterOptions['装备']?.slots,
        ];
      case '地图':
        return data.filterOptions['地图']?.types ?? const <String>[];
      default:
        return const <String>[];
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final favorites = FavoritesScope.of(context);

    final items = <_FavoriteItem>[];
    for (final id in favorites.ids) {
      final prefix = id.split(':').first;
      final key = id.split(':').last;
      switch (prefix) {
        case 'guide':
          final guide = data.guides.where((g) => g.id == key).firstOrNull;
          if (guide != null) {
            items.add(_FavoriteItem(
              id: id,
              title: guide.title,
              subtitle: '攻略',
              category: '攻略',
              filterValue: '',
              onTap: () => Navigator.of(context).push<void>(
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
            items.add(_FavoriteItem(
              id: id,
              title: character.name,
              subtitle: '角色 · ${character.role}',
              category: '角色',
              filterValue: character.role,
              onTap: () {
                Navigator.of(context).pop();
                widget.onOpenCompendium('角色', expandId: character.id);
              },
            ));
          }
          break;
        case 'skill':
          final skill = data.skills.where((s) => s.id == key).firstOrNull;
          if (skill != null) {
            items.add(_FavoriteItem(
              id: id,
              title: skill.name,
              subtitle: '武学 · ${skill.profession}',
              category: '武学',
              filterValue: skill.profession,
              onTap: () => Navigator.of(context).push<void>(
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
            items.add(_FavoriteItem(
              id: id,
              title: neigong.name,
              subtitle: '内功 · ${neigong.grade}',
              category: '内功',
              filterValue: neigong.grade,
              onTap: () => Navigator.of(context).push<void>(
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
            items.add(_FavoriteItem(
              id: id,
              title: equipment.name,
              subtitle: '装备 · ${equipment.slot}',
              category: '装备',
              filterValue: equipment.slot,
              onTap: () => Navigator.of(context).push<void>(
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
            items.add(_FavoriteItem(
              id: id,
              title: craft.name,
              subtitle: '技艺',
              category: '技艺',
              filterValue: '',
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => CraftDetailPage(entry: craft),
                ),
              ),
            ));
          }
          break;
        case 'talent':
          final talent = data.talents.where((t) => t.id == key).firstOrNull;
          if (talent != null) {
            items.add(_FavoriteItem(
              id: id,
              title: talent.name,
              subtitle: '天赋',
              category: '天赋',
              filterValue: '',
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => TalentDetailPage(entry: talent),
                ),
              ),
            ));
          }
          break;
        case 'map':
          final entry = data.mapEntries.where((e) => e.id == key).firstOrNull;
          if (entry != null) {
            items.add(_FavoriteItem(
              id: id,
              title: entry.name,
              subtitle: '地图 · ${entry.map.join('、')} · ${entry.type}',
              category: '地图',
              filterValue: entry.type,
              onTap: () => Navigator.of(context).push<void>(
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
            items.add(_FavoriteItem(
              id: id,
              title: entry.title,
              subtitle: '攻略 · ${entry.tag}',
              category: '攻略',
              filterValue: '',
              onTap: () {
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
    items.sort((a, b) => b.title.compareTo(a.title));

    final subOptions = _subOptionsOf(data, _filterType);
    final allSubLabel = subOptions.isEmpty ? '' : subOptions.first;
    final effectiveSub =
        subOptions.contains(_subFilter) ? _subFilter : allSubLabel;

    final filteredItems = items.where((item) {
      if (_filterType != '全部' && item.category != _filterType) return false;
      if (subOptions.isNotEmpty &&
          effectiveSub != allSubLabel &&
          item.filterValue != effectiveSub) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const _BackArrow(),
                  ),
                ),
                const Text(
                  '我的收藏',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Text(
                    '${filteredItems.length} 条',
                    style: const TextStyle(fontSize: 13, color: sub),
                  ),
                ),
              ],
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: AnimatedDropdown(
                      value: _filterType,
                      options: _categoriesOf(data),
                      display: (v) => v,
                      onChanged: (v) => setState(() {
                        _filterType = v;
                        _subFilter = '';
                      }),
                      buttonPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      buttonFontSize: 15,
                      buttonIconSize: 22,
                    ),
                  ),
                  if (subOptions.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: AnimatedDropdown(
                        value: effectiveSub,
                        options: subOptions,
                        display: (v) => v,
                        onChanged: (v) => setState(() => _subFilter = v),
                        buttonPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        buttonFontSize: 15,
                        buttonIconSize: 22,
                      ),
                    ),
                  ],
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
                        final item = filteredItems[i];
                        final id = item.id;
                        final title = item.title;
                        final subtitle = item.subtitle;
                        return ListCard(
                          onTap: item.onTap,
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
