import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/collection_store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  @override
  State<CollectionPage> createState() => _CollectionPageState();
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

class _Item {
  const _Item({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeValue,
    this.grade = '',
  });

  final String id;
  final String name;
  final String subtitle;
  final String badgeLabel;
  final String badgeValue;
  final String grade;
}

class _CollectionPageState extends State<CollectionPage> {
  static const _statuses = ['全部状态', '已收集', '未收集'];

  String _query = '';
  String _category = '武学'; // 默认武学
  String _subFilter = '全部';
  String _gradeFilter = '全部品级';
  String _status = '全部状态';
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<String> _categoriesOf(AppData data) {
    return data.filterOptions['收集记录']?.categories ?? const <String>[];
  }

  List<_Item> _itemsForCategory(AppData data) {
    switch (_category) {
      case '武学':
        return data.skills
            .map(
              (s) => _Item(
                id: 'skill:${s.id}',
                name: s.name,
                subtitle:
                    '${s.profession} · ${s.grade.isEmpty ? '?' : s.grade} · ${s.range}',
                badgeLabel: s.profession,
                badgeValue: s.profession,
                grade: s.grade.isEmpty ? '?' : s.grade,
              ),
            )
            .toList();
      case '内功':
        return data.neigong
            .map(
              (n) => _Item(
                id: 'neigong:${n.id}',
                name: n.name,
                subtitle: '内功 · ${n.grade}',
                badgeLabel: n.grade,
                badgeValue: n.grade,
              ),
            )
            .toList();
      default:
        return data.equipment
            .map(
              (e) => _Item(
                id: 'equipment:${e.id}',
                name: e.name,
                subtitle: '${e.slot} · ${e.grade.isEmpty ? '?' : e.grade}',
                badgeLabel: e.slot,
                badgeValue: e.slot,
                grade: e.grade.isEmpty ? '?' : e.grade,
              ),
            )
            .toList();
    }
  }

  String get _subAllLabel {
    switch (_category) {
      case '武学':
        return '全部流派';
      case '内功':
        return '全部品级';
      default:
        return '全部部位';
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final store = CollectionScope.of(context);
    final categories = _categoriesOf(data);
    final query = _query.trim();

    bool collectedOf(String id) => store.isCollected(id);

    // 当前大类全部 items
    final allItems = _itemsForCategory(data);
    final subValues = _category == '武学'
        ? data.filterOptions['武学']?.professions ?? const <String>[]
        : _category == '内功'
            ? data.filterOptions['内功']?.grades ?? const <String>[]
            : data.filterOptions['装备']?.slots ?? const <String>[];
    final options = [_subAllLabel, ...subValues];

    // 若当前 _subFilter 不在 options 中（含切大类后），回退为全部
    final effectiveSub =
        options.contains(_subFilter) ? _subFilter : _subAllLabel;

    // 武学与装备品级选项
    final gradeOptions = _category == '武学'
        ? [
            '全部品级',
            ...(data.filterOptions['武学']?.grades ?? const <String>[]),
          ]
        : _category == '装备'
            ? [
                '全部品级',
                ...(data.filterOptions['装备']?.grades ?? const <String>[]),
              ]
            : <String>[];

    final filtered = allItems.where((it) {
      if (effectiveSub != _subAllLabel && it.badgeValue != effectiveSub)
        return false;
      if ((_category == '武学' || _category == '装备') &&
          _gradeFilter != '全部品级' &&
          it.grade != _gradeFilter) return false;
      if (_status == '已收集' && !collectedOf(it.id)) return false;
      if (_status == '未收集' && collectedOf(it.id)) return false;
      if (query.isNotEmpty &&
          !it.name.contains(query) &&
          !it.subtitle.contains(query)) return false;
      return true;
    }).toList();

    // 全部三类的总进度
    final allSkills = data.skills.map((s) => 'skill:${s.id}');
    final allNeigong = data.neigong.map((n) => 'neigong:${n.id}');
    final allEquipment = data.equipment.map((e) => 'equipment:${e.id}');
    final totalAll =
        data.skills.length + data.neigong.length + data.equipment.length;
    final collectedAll = [
      ...allSkills,
      ...allNeigong,
      ...allEquipment,
    ].where((id) => store.isCollected(id)).length;
    final progress = totalAll == 0 ? 0.0 : collectedAll / totalAll;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Padding(
                            padding: EdgeInsets.only(right: 16),
                            child: _BackArrow(),
                          ),
                        ),
                        const Text(
                          '收集记录',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$collectedAll / $totalAll 已收集',
                          style: const TextStyle(fontSize: 14, color: sub),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Stack(
                        children: [
                          LinearProgressIndicator(
                            value: progress,
                            minHeight: 10,
                            backgroundColor: chipBg,
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(primary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${filtered.length} 项 · 勾选左侧方框标记为已收集',
                            style: const TextStyle(fontSize: 13, color: sub),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${(progress * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      focusNode: _searchFocusNode,
                      onTapOutside: (_) => _searchFocusNode.unfocus(),
                      onChanged: (value) => setState(() => _query = value),
                      decoration: InputDecoration(
                        hintText: '搜索名称、流派、部位',
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedDropdown(
                            value: _category,
                            options: categories,
                            display: (v) => v,
                            onChanged: (value) => setState(() {
                              _category = value;
                              _subFilter = '全部';
                              _gradeFilter = '全部品级';
                            }),
                            buttonPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AnimatedDropdown(
                            value: effectiveSub,
                            options: options,
                            display: (v) => v,
                            onChanged: (value) =>
                                setState(() => _subFilter = value),
                            buttonPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedDropdown(
                            value: _status,
                            options: _statuses,
                            display: (v) => v,
                            onChanged: (value) =>
                                setState(() => _status = value),
                            buttonPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                        if (_category == '武学' || _category == '装备') ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: AnimatedDropdown(
                              value: _gradeFilter,
                              options: gradeOptions,
                              display: (v) => v,
                              onChanged: (value) =>
                                  setState(() => _gradeFilter = value),
                              buttonPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Container(
                      height: 1,
                      color: cardBorder,
                      margin: const EdgeInsets.fromLTRB(0, 12, 0, 0),
                    ),
                  ],
                ),
              ),
            ),
            if (filtered.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      '没有匹配的条目',
                      style: TextStyle(fontSize: 14, color: sub),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    return Column(
                      children: [
                        if (i > 0) const SizedBox(height: 2),
                        _collectionRow(
                            filtered[i], collectedOf(filtered[i].id)),
                        if (i < filtered.length - 1)
                          Container(height: 1, color: cardBorder),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _collectionRow(_Item item, bool collected) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Checkbox(
            value: collected,
            onChanged: (_) => CollectionScope.of(context).toggle(item.id),
            activeColor: primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: collected ? ink : sub,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.subtitle,
                  style: const TextStyle(fontSize: 13, color: sub),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
