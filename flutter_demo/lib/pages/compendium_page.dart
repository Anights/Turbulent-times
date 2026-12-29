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
  const CompendiumPage({
    super.key,
    this.initialCategory = '角色',
    this.initialExpandedId,
  });

  final String initialCategory;
  final String? initialExpandedId;

  @override
  State<CompendiumPage> createState() => _CompendiumPageState();
}

class _CompendiumPageState extends State<CompendiumPage> {
  String _category = '角色';
  String _query = '';
  String _professionFilter = '全部';
  String _gradeFilter = '全部品级';
  String _slotFilter = '全部部位';
  String _sort = '';
  bool _ascending = false;
  final Set<String> _expanded = <String>{};
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    final initialId = widget.initialExpandedId;
    if (initialId != null) _expanded.add(initialId);
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<CharacterInfo> _filteredCharacters(
      AppData data, String sort, bool ascending) {
    final query = _query.trim();
    final list = data.characters.where((c) {
      if (_professionFilter != '全部' && c.role != _professionFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return c.name.contains(query) || c.role.contains(query);
    }).toList();
    if (sort == '生命成长') {
      list.sort((a, b) => ascending
          ? a.hpCoef.compareTo(b.hpCoef)
          : b.hpCoef.compareTo(a.hpCoef));
    } else if (sort == '攻击成长') {
      list.sort((a, b) => ascending
          ? a.atkCoef.compareTo(b.atkCoef)
          : b.atkCoef.compareTo(a.atkCoef));
    } else {
      list.sort((a, b) => ascending
          ? a.totalCoef.compareTo(b.totalCoef)
          : b.totalCoef.compareTo(a.totalCoef));
    }
    return list;
  }

  List<SkillEntry> _filteredSkills(AppData data, String sort, bool ascending) {
    final query = _query.trim();
    final list = data.skills.where((s) {
      if (_professionFilter != '全部' && s.profession != _professionFilter) {
        return false;
      }
      if (_gradeFilter != '全部品级' && s.grade != _gradeFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return s.name.contains(query) ||
          s.effect.contains(query) ||
          s.obtain.contains(query);
    }).toList();
    if (sort == '速度') {
      list.sort((a, b) => ascending
          ? a.speed.compareTo(b.speed)
          : b.speed.compareTo(a.speed));
    } else {
      list.sort((a, b) => ascending
          ? a.power.compareTo(b.power)
          : b.power.compareTo(a.power));
    }
    return list;
  }

  List<NeigongEntry> _filteredNeigong(
      AppData data, String sort, bool ascending) {
    final query = _query.trim();
    final list = data.neigong.where((n) {
      if (_gradeFilter != '全部品级' && n.grade != _gradeFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return n.name.contains(query) ||
          n.rows.any((r) =>
              r.$1.contains(query) || r.$2.contains(query));
    }).toList();
    if (sort.startsWith('免伤')) {
      list.sort((a, b) => ascending
          ? a.sortDamageReduction.compareTo(b.sortDamageReduction)
          : b.sortDamageReduction.compareTo(a.sortDamageReduction));
    } else if (sort.startsWith('气血')) {
      list.sort((a, b) =>
          ascending ? a.sortHp.compareTo(b.sortHp) : b.sortHp.compareTo(a.sortHp));
    } else if (sort.startsWith('攻击')) {
      list.sort((a, b) =>
          ascending ? a.sortAtk.compareTo(b.sortAtk) : b.sortAtk.compareTo(a.sortAtk));
    } else {
      list.sort((a, b) => a.name.compareTo(b.name));
    }
    return list;
  }

  List<EquipmentEntry> _filteredEquipment(AppData data) {
    final query = _query.trim();
    final list = data.equipment.where((e) {
      if (_slotFilter != '全部部位' && e.slot != _slotFilter) {
        return false;
      }
      if (_gradeFilter != '全部品级' &&
          (e.grade.isEmpty ? '?' : e.grade) != _gradeFilter) {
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

  List<TalentEntry> _filteredTalents(AppData data) {
    final query = _query.trim();
    final list = data.talents.where((t) {
      if (query.isEmpty) return true;
      return t.name.contains(query) ||
          t.rows.any((r) =>
              r.$1.contains(query) || r.$2.contains(query));
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  List<DungeonDropEntry> _filteredDungeonDrops(AppData data) {
    final query = _query.trim();
    final list = data.dungeonDrops.where((d) {
      // 过滤：至少有一个 boss 有掉落物
      if (!d.bosses.any((b) => b.drops.isNotEmpty)) return false;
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

  void _switchCategory(String value, AppData data) {
    setState(() {
      _category = value;
      _professionFilter = '全部';
      _gradeFilter = '全部品级';
      _slotFilter = '全部部位';
      _expanded.clear();
      _query = '';
      _searchController.clear();
      _sort = _sortsFor(value, data).firstOrNull ?? '';
    });
    // 回到顶部，让新分类的筛选栏与搜索框重新可见。
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  List<String> _categoriesOf(AppData data) {
    return data.filterOptions['图鉴']?.categories ?? const <String>[];
  }

  List<String> _sortsFor(String category, AppData data) {
    final sorts = data.filterOptions['图鉴'];
    if (sorts == null) return const <String>[];
    if (category == '角色') return sorts.characterSorts;
    if (category == '内功') return sorts.neigongSorts;
    return sorts.skillSorts;
  }

  void _toggle(String id) {
    setState(() {
      if (!_expanded.remove(id)) _expanded.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final isCharacter = _category == '角色';
    final isSkill = _category == '武学';
    final isNeigong = _category == '内功';
    final isEquipment = _category == '装备';
    final isDungeon = _category == '副本掉落';
    final isTalent = _category == '天赋';
    final categories = _categoriesOf(data);
    final sorts = _sortsFor(_category, data);
    final sort = sorts.contains(_sort) ? _sort : sorts.firstOrNull ?? '';
    final characterProfessions =
        data.filterOptions['角色']?.professions ?? const <String>[];
    // 只计算当前分类的过滤结果，避免每次 setState 都处理全部六类数据。
    final List<Object> shownList = isCharacter
        ? _filteredCharacters(data, sort, _ascending)
        : isSkill
            ? _filteredSkills(data, sort, _ascending)
            : isNeigong
                ? _filteredNeigong(data, sort, _ascending)
                : isEquipment
                    ? _filteredEquipment(data)
                    : isTalent
                        ? _filteredTalents(data)
                        : isDungeon
                            ? _filteredDungeonDrops(data)
                            : _filteredCrafts(data);
    final shown = shownList.length;
    final total = isCharacter
        ? data.characters.length
        : isSkill
            ? data.skills.length
            : isNeigong
                ? data.neigong.length
                : isEquipment
                    ? data.equipment.length
                    : isTalent
                        ? data.talents.length
                        : isDungeon
                            ? data.dungeonDrops.length
                            : data.crafts.length;
    final slots = data.filterOptions['装备']?.slots ?? const <String>[];
    final professions = data.filterOptions['武学']?.professions ??
        const <String>[];
    final skillGrades = data.filterOptions['武学']?.grades ?? const <String>[];
    final neigongGrades = data.filterOptions['内功']?.grades ??
        const <String>[];
    final equipmentGrades =
        data.filterOptions['装备']?.grades ?? const <String>[];
    final searchHint = isDungeon
        ? '名称、属性或获取方式'
        : isSkill
            ? '名称或获取方式'
            : '名称或获取途径';
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  const Text(
                    '图鉴',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 140,
                    child: _categoryDropdown(categories),
                  ),
                  const Spacer(),
                  Text(
                    '$shown / $total ${isDungeon ? '个副本' : '条'}',
                    style: const TextStyle(fontSize: 12, color: sub),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CustomScrollView(
                controller: _scrollController,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isCharacter)
                            Row(
                              children: [
                                Expanded(
                                  child: _dropdown(
                                    value: ['全部', ...characterProfessions]
                                            .contains(_professionFilter)
                                        ? _professionFilter
                                        : '全部',
                                    options: ['全部', ...characterProfessions],
                                    display: (v) => v == '全部' ? '全部职业' : v,
                                    onChanged: (v) =>
                                        setState(() => _professionFilter = v),
                                  ),
                                ),
                              ],
                            )
                          else if (isSkill)
                            Row(
                              children: [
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
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _dropdown(
                                    value: ['全部品级', ...skillGrades]
                                            .contains(_gradeFilter)
                                        ? _gradeFilter
                                        : '全部品级',
                                    options: ['全部品级', ...skillGrades],
                                    display: (v) => v,
                                    onChanged: (v) =>
                                        setState(() => _gradeFilter = v),
                                  ),
                                ),
                              ],
                            )
                          else if (isNeigong)
                            Row(
                              children: [
                                Expanded(
                                  child: _dropdown(
                                    value: ['全部品级', ...neigongGrades]
                                            .contains(_gradeFilter)
                                        ? _gradeFilter
                                        : '全部品级',
                                    options: ['全部品级', ...neigongGrades],
                                    display: (v) => v,
                                    onChanged: (v) =>
                                        setState(() => _gradeFilter = v),
                                  ),
                                ),
                              ],
                            )
                          else if (isEquipment)
                            Row(
                              children: [
                                Expanded(
                                  child: _dropdown(
                                    value: ['全部部位', ...slots]
                                            .contains(_slotFilter)
                                        ? _slotFilter
                                        : '全部部位',
                                    options: ['全部部位', ...slots],
                                    display: (v) => v == '全部部位' ? '全部部位' : v,
                                    onChanged: (v) =>
                                        setState(() => _slotFilter = v),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _dropdown(
                                    value: ['全部品级', ...equipmentGrades]
                                            .contains(_gradeFilter)
                                        ? _gradeFilter
                                        : '全部品级',
                                    options: ['全部品级', ...equipmentGrades],
                                    display: (v) => v,
                                    onChanged: (v) =>
                                        setState(() => _gradeFilter = v),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 10),
                          _searchField(searchHint),
                          if (isCharacter || isSkill || isNeigong) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Text('排序：',
                                    style: TextStyle(fontSize: 13, color: sub)),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    children: [
                                      for (final item in sorts)
                                        _chip(
                                          item.endsWith('降序')
                                              ? item.substring(
                                                  0, item.length - 2)
                                              : item,
                                          item == sort,
                                          !_ascending ? '↓' : '↑',
                                          item == sort,
                                          () => setState(() {
                                            if (_sort == item) {
                                              _ascending = !_ascending;
                                            } else {
                                              _sort = item;
                                            }
                                          }),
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
                  final item = shownList[index];
                  if (isCharacter) return _characterCard(item as CharacterInfo);
                  if (isSkill) return _skillCard(item as SkillEntry);
                  if (isNeigong) return _neigongCard(item as NeigongEntry);
                  if (isEquipment) return _equipmentCard(item as EquipmentEntry);
                  if (isTalent) return _talentCard(item as TalentEntry);
                  if (isDungeon) return _dungeonCard(item as DungeonDropEntry);
                  return _craftCard(item as CraftEntry);
                },
              ),
            ),
                ],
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
    return AnimatedDropdown(
      value: value,
      options: options,
      display: display,
      onChanged: onChanged,
      buttonPadding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 10,
      ),
    );
  }

  Widget _categoryDropdown(List<String> categories) {
    return _dropdown(
      value: categories.contains(_category)
          ? _category
          : categories.firstOrNull ?? _category,
      options: categories,
      display: (v) => v,
      onChanged: (v) {
        if (v != _category) _switchCategory(v, AppDataScope.of(context));
      },
    );
  }

  Widget _chip(
    String label,
    bool selected,
    String arrow,
    bool showArrow,
    VoidCallback onTap,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : ink,
              ),
            ),
            if (showArrow) ...[
              const SizedBox(width: 4),
              Text(
                arrow,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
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
                      '${character.role} · 生命成长 ${formatCoef(character.hpCoef)} · 攻击成长 ${formatCoef(character.atkCoef)}',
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
                Builder(builder: (context) {
                  final data = AppDataScope.of(context);
                  final talent = data.talents
                      .where((t) => t.id == character.talentId)
                      .firstOrNull;
                  if (talent == null) return const SizedBox.shrink();
                  final desc = talent.rows
                      .map((r) => r.$2)
                      .where((v) => v.isNotEmpty)
                      .join('；');
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '天赋：',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: achievementGold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              desc.isEmpty ? talent.name : '${talent.name}：$desc',
                              style: const TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  );
                }),
                for (final (i, skill) in character.skills.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skill.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: sub,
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
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      onTapOutside: (_) => _searchFocusNode.unfocus(),
      onChanged: (value) => setState(() => _query = value),
      decoration: InputDecoration(
        hintText: hint,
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
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: cardBorder),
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
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Text.rich(
                                        TextSpan(
                                          style: const TextStyle(
                                            fontSize: 13,
                                            height: 1.5,
                                            color: ink,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: label,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: primary,
                                              ),
                                            ),
                                            const TextSpan(text: '  '),
                                            TextSpan(text: value),
                                          ],
                                        ),
                                        textAlign: TextAlign.left,
                                      ),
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
    final visibleBosses =
        entry.bosses.where((b) => b.drops.isNotEmpty).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: cardBorder),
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
                      '${visibleBosses.length} 个 Boss · ${visibleBosses.fold(0, (sum, b) => sum + b.drops.length)} 项掉落',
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
              child: open && visibleBosses.isNotEmpty
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final boss in visibleBosses) ...[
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
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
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
      badge: entry.grade.isEmpty ? null : entry.grade,
      summary:
          '${entry.grade.isEmpty ? '?' : entry.grade} · 免伤 ${entry.sortDamageReduction}% · 血量 ${entry.sortHp}% · 攻击 ${entry.sortAtk}%',
      rows: entry.effectRows,
    );
  }

  Widget _equipmentCard(EquipmentEntry entry) {
    return _expandableCard(
      id: 'equipment:${entry.id}',
      name: entry.name,
      badge: entry.grade.isEmpty ? null : entry.grade,
      summary: entry.statTag,
      rows: entry.rows,
    );
  }

  Widget _craftCard(CraftEntry entry) {
    return _expandableCard(
      id: 'craft:${entry.id}',
      name: entry.name,
      badge: null,
      summary: '${entry.scope} · 上限 ${entry.levelCap} 级',
      rows: entry.rows,
    );
  }

  Widget _talentCard(TalentEntry entry) {
    return _expandableCard(
      id: 'talent:${entry.id}',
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
        if (skill.loneBook) ('孤本', true),
      ],
      summary:
          '${skill.grade.isEmpty ? '?' : skill.grade} · 威力 ${skill.power} · 速度 ${skill.speed} · ${skill.range}',
      onOpen: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => SkillDetailPage(skill: skill),
        ),
      ),
    );
  }
}
