import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'detail_pages.dart';

String formatCoef(double value) {
  final text = value.toStringAsFixed(2);
  return text.endsWith('0') ? text.substring(0, text.length - 1) : text;
}

class CompendiumPage extends StatefulWidget {
  const CompendiumPage({super.key, this.initialCategory = '角色'});

  final String initialCategory;

  static const _categories = ['角色', '武学', '内功', '装备', '技艺', '副本掉落'];
  static const _characterSorts = ['综合成长降序', '生命成长', '攻击成长'];
  static const _skillSorts = ['威力降序', '速度'];
  static const _characterProfessions = ['全部', '拳法', '剑法', '刀法', '棍法'];
  static const _skillGrades = ['全部等级', '绝学', '上乘', '中阶', '下阶'];

  @override
  State<CompendiumPage> createState() => _CompendiumPageState();
}

class _CompendiumPageState extends State<CompendiumPage> {
  String _category = '角色';
  String _query = '';
  String _professionFilter = '全部';
  String _gradeFilter = '全部等级';
  String _slotFilter = '全部部位';
  String _sort = CompendiumPage._characterSorts.first;
  final Set<String> _expanded = <String>{};
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _sort = _category == '技能'
        ? CompendiumPage._skillSorts.first
        : CompendiumPage._characterSorts.first;
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<CharacterInfo> _filteredCharacters(AppData data) {
    final query = _query.trim();
    final list = data.characters.where((c) {
      if (_professionFilter != '全部' && c.role != _professionFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return c.name.contains(query) || c.role.contains(query);
    }).toList();
    if (_sort == '生命成长') {
      list.sort((a, b) => b.hpCoef.compareTo(a.hpCoef));
    } else if (_sort == '攻击成长') {
      list.sort((a, b) => b.atkCoef.compareTo(a.atkCoef));
    } else {
      list.sort((a, b) => b.totalCoef.compareTo(a.totalCoef));
    }
    return list;
  }

  List<SkillEntry> _filteredSkills(AppData data) {
    final query = _query.trim();
    final list = data.skills.where((s) {
      if (_professionFilter != '全部' && s.profession != _professionFilter) {
        return false;
      }
      if (_gradeFilter != '全部等级' && s.grade != _gradeFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return s.name.contains(query) ||
          s.effect.contains(query) ||
          s.obtain.contains(query);
    }).toList();
    if (_sort == '速度') {
      list.sort((a, b) => b.speed.compareTo(a.speed));
    } else {
      list.sort((a, b) => b.power.compareTo(a.power));
    }
    return list;
  }

  List<NeigongEntry> _filteredNeigong(AppData data) {
    final query = _query.trim();
    final list = data.neigong.where((n) {
      if (_gradeFilter != '全部等级' && n.grade != _gradeFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return n.name.contains(query) ||
          n.rows.any((r) =>
              r.$1.contains(query) || r.$2.contains(query));
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<EquipmentEntry> _filteredEquipment(AppData data) {
    final query = _query.trim();
    final list = data.equipment.where((e) {
      if (_slotFilter != '全部部位' && e.slot != _slotFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return e.name.contains(query) ||
          e.rows.any((r) =>
              r.$1.contains(query) || r.$2.contains(query));
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<CraftEntry> _filteredCrafts(AppData data) {
    final query = _query.trim();
    final list = data.crafts.where((c) {
      if (query.isEmpty) return true;
      return c.name.contains(query) ||
          c.rows.any((r) =>
              r.$1.contains(query) || r.$2.contains(query));
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<DungeonDropEntry> _filteredDungeonDrops(AppData data) {
    final query = _query.trim();
    final list = data.dungeonDrops.where((d) {
      if (query.isEmpty) return true;
      if (d.name.contains(query)) return true;
      return d.bosses.any(
        (b) =>
            b.name.contains(query) ||
            b.drops.any(
              (i) =>
                  i.name.contains(query) ||
                  i.attribute.contains(query) ||
                  i.method.contains(query),
            ),
      );
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  void _switchCategory(String value) {
    setState(() {
      _category = value;
      _professionFilter = '全部';
      _gradeFilter = '全部等级';
      _slotFilter = '全部部位';
      _expanded.clear();
      _sort = value == '角色'
          ? CompendiumPage._characterSorts.first
          : CompendiumPage._skillSorts.first;
    });
  }

  void _toggle(String id) {
    setState(() {
      if (!_expanded.remove(id)) _expanded.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final characters = _filteredCharacters(data);
    final skills = _filteredSkills(data);
    final neigong = _filteredNeigong(data);
    final equipment = _filteredEquipment(data);
    final crafts = _filteredCrafts(data);
    final dungeonDrops = _filteredDungeonDrops(data);
    final isCharacter = _category == '角色';
    final isSkill = _category == '武学';
    final isNeigong = _category == '内功';
    final isEquipment = _category == '装备';
    final isDungeon = _category == '副本掉落';
    final shown = isCharacter
        ? characters.length
        : isSkill
            ? skills.length
            : isNeigong
                ? neigong.length
                : isEquipment
                    ? equipment.length
                    : isDungeon
                        ? dungeonDrops.length
                        : crafts.length;
    final total = isCharacter
        ? data.characters.length
        : isSkill
            ? data.skills.length
            : isNeigong
                ? data.neigong.length
                : isEquipment
                    ? data.equipment.length
                    : isDungeon
                        ? data.dungeonDrops.length
                        : data.crafts.length;
    final slots = data.equipment.map((e) => e.slot).toSet().toList();
    final professions = data.skills.map((s) => s.profession).toSet().toList();
    final sorts =
        isCharacter ? CompendiumPage._characterSorts : CompendiumPage._skillSorts;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$_category图鉴',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const Spacer(),
                Text(
                  '$shown / $total ${isDungeon ? '个副本' : '条'}',
                  style: const TextStyle(fontSize: 12, color: sub),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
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
                Expanded(child: _categoryDropdown()),
              ],
            ),
            const SizedBox(height: 8),
            if (isCharacter) ...[
              Row(
                children: [
                  const SizedBox(
                    width: 40,
                    child: Text(
                      '职业',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final profession
                              in CompendiumPage._characterProfessions)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: _chip(
                                profession,
                                profession == _professionFilter,
                                () => setState(
                                    () => _professionFilter = profession),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _searchField('名称或获取途径'),
            ] else if (isSkill) ...[
              Row(
                children: [
                  const SizedBox(
                    width: 40,
                    child: Text(
                      '职业',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _dropdown(
                      value: ['全部', ...professions]
                              .contains(_professionFilter)
                          ? _professionFilter
                          : '全部',
                      options: ['全部', ...professions],
                      display: (v) => v == '全部' ? '全部职业' : v,
                      onChanged: (v) =>
                          setState(() => _professionFilter = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const SizedBox(
                    width: 40,
                    child: Text(
                      '等级',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _dropdown(
                      value: CompendiumPage._skillGrades
                              .contains(_gradeFilter)
                          ? _gradeFilter
                          : '全部等级',
                      options: CompendiumPage._skillGrades,
                      display: (v) => v,
                      onChanged: (v) => setState(() => _gradeFilter = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _searchField('名称或获取方式'),
            ] else if (isNeigong) ...[
              Row(
                children: [
                  const SizedBox(
                    width: 40,
                    child: Text(
                      '等级',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _dropdown(
                      value: CompendiumPage._skillGrades
                              .contains(_gradeFilter)
                          ? _gradeFilter
                          : '全部等级',
                      options: CompendiumPage._skillGrades,
                      display: (v) => v,
                      onChanged: (v) => setState(() => _gradeFilter = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _searchField('名称或获取途径'),
            ] else if (isEquipment) ...[
              Row(
                children: [
                  const SizedBox(
                    width: 40,
                    child: Text(
                      '部位',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _dropdown(
                      value: ['全部部位', ...slots].contains(_slotFilter)
                          ? _slotFilter
                          : '全部部位',
                      options: ['全部部位', ...slots],
                      display: (v) => v == '全部部位' ? '全部部位' : v,
                      onChanged: (v) => setState(() => _slotFilter = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _searchField('名称或获取途径'),
            ] else if (isDungeon) ...[
              _searchField('名称、属性或获取方式'),
            ] else ...[
              _searchField('名称或获取方式'),
            ],
            if (isCharacter || isSkill) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('排序：', style: TextStyle(fontSize: 12, color: sub)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      children: [
                        for (final sort in sorts)
                          _chip(
                            sort,
                            sort == _sort,
                            () => setState(() => _sort = sort),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            Container(
              height: 1,
              color: cardBorder,
              margin: const EdgeInsets.symmetric(vertical: 8),
            ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              sliver: SliverList.builder(
                itemCount: shown == 0 ? 1 : shown,
                itemBuilder: (context, index) {
                  if (shown == 0) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          '没有匹配的条目',
                          style: TextStyle(fontSize: 14, color: sub),
                        ),
                      ),
                    );
                  }
                  if (isCharacter) return _characterCard(characters[index]);
                  if (isSkill) return _skillCard(skills[index]);
                  if (isNeigong) return _neigongCard(neigong[index]);
                  if (isEquipment) return _equipmentCard(equipment[index]);
                  if (isDungeon) return _dungeonCard(dungeonDrops[index]);
                  return _craftCard(crafts[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String value,
    required List<String> options,
    required String Function(String) display,
    required ValueChanged<String> onChanged,
  }) {
    return _AnimatedDropdown(
      value: value,
      options: options,
      display: display,
      onChanged: onChanged,
    );
  }

  Widget _categoryDropdown() {
    return _dropdown(
      value: CompendiumPage._categories.contains(_category)
          ? _category
          : CompendiumPage._categories.first,
      options: CompendiumPage._categories,
      display: (v) => v,
      onChanged: (v) {
        if (v != _category) _switchCategory(v);
      },
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : ink,
          ),
        ),
      ),
    );
  }

  Widget _characterCard(CharacterInfo character) {
    final open = _expanded.contains(character.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListCard(
        onTap: () => _toggle(character.id),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    character.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${character.role} · 生命系数 ${formatCoef(character.hpCoef)} · 攻击系数 ${formatCoef(character.atkCoef)}',
                      textAlign: TextAlign.end,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: sub),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    open ? Icons.remove_circle_outline : Icons.add_circle_outline,
                    size: 18,
                    color: sub,
                  ),
                ],
              ),
              if (open) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      '流派',
                      style: TextStyle(fontSize: 13, color: sub),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        character.role,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    FavoriteButton(id: 'char:${character.id}'),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: cardBorder),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      _growthCell('生命成长', formatCoef(character.hpCoef)),
                      _growthDivider(),
                      _growthCell('攻击成长', formatCoef(character.atkCoef)),
                      _growthDivider(),
                      _growthCell(
                        '综合成长',
                        formatCoef(character.totalCoef),
                        highlight: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                for (final (i, skill) in character.skills.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skill.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: i == 0 ? achievementGold : sub,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          skill.desc,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _growthCell(String label, String value, {bool highlight = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: sub)),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: highlight ? primary : ink,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _growthDivider() {
    return Container(width: 1, height: 38, color: cardBorder);
  }

  Widget _searchField(String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '搜索',
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: ink),
        ),
        const SizedBox(height: 4),
        TextField(
          focusNode: _searchFocusNode,
          onTapOutside: (_) => _searchFocusNode.unfocus(),
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget _badgeCard({
    required String id,
    required String name,
    required List<(String, bool)> badges,
    required String summary,
    required VoidCallback onOpen,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ListCard(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        for (final (text, filled) in badges) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: filled ? primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              text,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: filled ? Colors.white : ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      summary,
                      style: const TextStyle(fontSize: 12, color: sub),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              FavoriteButton(id: id, compact: true),
              const SizedBox(width: 4),
              const Text(
                '详情',
                style: TextStyle(fontSize: 13, color: sub),
              ),
              const SizedBox(width: 2),
              const Icon(Icons.chevron_right, size: 18, color: sub),
            ],
          ),
        ),
      ),
    );
  }

  Widget _expandableCard({
    required String id,
    required String name,
    required String? badge,
    required String summary,
    required List<(String, String)> rows,
  }) {
    final open = _expanded.contains(id);
    final visibleRows = [
      for (final (label, value) in rows)
        if (value.isNotEmpty) (label, value),
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: primary),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => _toggle(id),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(11, 10, 12, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (badge != null) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: primary,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    badge,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: ink,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              FavoriteButton(id: id, compact: true),
                              AnimatedRotation(
                                turns: open ? 0.5 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: sub,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          Text(
                            summary,
                            style: const TextStyle(fontSize: 12, color: sub),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: open && visibleRows.isNotEmpty
                        ? Container(
                            padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                            child: Column(
                              children: [
                                for (final (i, (label, value))
                                    in visibleRows.indexed) ...[
                                  if (i > 0)
                                    Container(height: 1, color: cardBorder),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 72,
                                          child: Text(
                                            label,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: primary,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            value,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              height: 1.5,
                                              color: ink,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dungeonCard(DungeonDropEntry entry) {
    final open = _expanded.contains('dungeon:${entry.id}');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => _toggle('dungeon:${entry.id}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Column(
                  children: [
                    const Text(
                      '副本掉落',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            entry.name,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        AnimatedRotation(
                          turns: open ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: sub,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${entry.bosses.length} 个 Boss · ${entry.dropCount} 项掉落',
                      style: const TextStyle(fontSize: 12, color: sub),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: open && entry.bosses.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final boss in entry.bosses) ...[
                            _dungeonBossSection(boss),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dungeonBossSection(DropBoss boss) {
    final open = _expanded.contains('boss:${boss.id}');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _toggle('boss:${boss.id}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      boss.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${boss.drops.length} 项掉落',
                    style: const TextStyle(fontSize: 12, color: sub),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: open && boss.drops.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final drop in boss.drops) ...[
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: cardBorder),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        drop.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: ink,
                                        ),
                                      ),
                                    ),
                                    if (drop.attribute.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        drop.attribute,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: sub,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (drop.method.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    drop.method,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: primary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _neigongCard(NeigongEntry entry) {
    return _expandableCard(
      id: 'neigong:${entry.id}',
      name: entry.name,
      badge: entry.grade,
      summary: entry.rows.firstOrNull?.$2 ?? '',
      rows: entry.rows,
    );
  }

  Widget _equipmentCard(EquipmentEntry entry) {
    return _expandableCard(
      id: 'equipment:${entry.id}',
      name: entry.name,
      badge: entry.slot,
      summary: entry.rows.firstOrNull?.$2 ?? '',
      rows: entry.rows,
    );
  }

  Widget _craftCard(CraftEntry entry) {
    return _expandableCard(
      id: 'craft:${entry.id}',
      name: entry.name,
      badge: null,
      summary: entry.rows.firstOrNull?.$2 ?? '',
      rows: entry.rows,
    );
  }

  Widget _skillCard(SkillEntry skill) {
    return _badgeCard(
      id: 'skill:${skill.id}',
      name: skill.name,
      badges: [
        (skill.profession, true),
        (skill.grade == '绝学' ? '孤本' : skill.grade, skill.grade == '绝学'),
      ],
      summary: '威力 ${skill.power} · 速度 ${skill.speed} · ${skill.obtain}',
      onOpen: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SkillDetailPage(skill: skill),
        ),
      ),
    );
  }
}

class _AnimatedDropdown extends StatefulWidget {
  const _AnimatedDropdown({
    required this.value,
    required this.options,
    required this.display,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final String Function(String) display;
  final ValueChanged<String> onChanged;

  @override
  State<_AnimatedDropdown> createState() => _AnimatedDropdownState();
}

class _AnimatedDropdownState extends State<_AnimatedDropdown> {
  final LayerLink _link = LayerLink();
  final GlobalKey _buttonKey = GlobalKey();
  OverlayEntry? _entry;
  bool _open = false;
  double _buttonWidth = 0;

  void _toggle() {
    if (_open) {
      _close();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    final box =
        _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _buttonWidth = box.size.width;
    final overlay = Overlay.of(context);
    _entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
            child: const SizedBox.expand(),
          ),
          CompositedTransformFollower(
            link: _link,
            targetAnchor: Alignment.bottomLeft,
            followerAnchor: Alignment.topLeft,
            offset: const Offset(0, 4),
            child: _MenuPanel(
              width: _buttonWidth,
              options: widget.options,
              value: widget.value,
              display: widget.display,
              onSelect: (v) {
                _close();
                widget.onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
    overlay.insert(_entry!);
    setState(() => _open = true);
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() => _open = false);
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OutlinedButton(
        key: _buttonKey,
        onPressed: _toggle,
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: const Color(0xFFF9F1EA),
          side: BorderSide(color: _open ? primary : cardBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          minimumSize: const Size(0, 0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.display(widget.value),
                style: const TextStyle(fontSize: 13, color: ink),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            AnimatedRotation(
              turns: _open ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(
                Icons.keyboard_arrow_down,
                color: primary,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuPanel extends StatefulWidget {
  const _MenuPanel({
    required this.width,
    required this.options,
    required this.value,
    required this.display,
    required this.onSelect,
  });

  final double width;
  final List<String> options;
  final String value;
  final String Function(String) display;
  final ValueChanged<String> onSelect;

  @override
  State<_MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<_MenuPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    reverseDuration: const Duration(milliseconds: 150),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final menuWidth = widget.width.clamp(140.0, screenWidth - 24);
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1.0).animate(_fade),
        alignment: Alignment.topCenter,
        child: Material(
          color: const Color(0xFFF9F1EA),
          elevation: 4,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: menuWidth,
            decoration: BoxDecoration(
              border: Border.all(color: cardBorder),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, option) in widget.options.indexed) ...[
                  if (i > 0)
                    Container(height: 1, color: cardBorder),
                  InkWell(
                    onTap: () => widget.onSelect(option),
                    child: Container(
                      color: option == widget.value
                          ? primary
                          : Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Text(
                        widget.display(option),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: option == widget.value
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color:
                              option == widget.value ? Colors.white : ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
