import 'dart:convert';

import 'package:flutter/material.dart';
import 'asset_crypto.dart';

class GroupInfo {
  const GroupInfo({required this.tag, required this.number});

  final String tag;
  final String number;
}

class SiteMeta {
  const SiteMeta({
    required this.title,
    required this.subtitle,
    required this.authors,
    required this.groups,
  });

  final String title;
  final String subtitle;
  final String authors;
  final List<GroupInfo> groups;

  factory SiteMeta.fromJson(Map<String, dynamic> json) => SiteMeta(
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        authors: json['authors'] as String,
        groups: (json['groups'] as List<dynamic>)
            .map((g) =>
                GroupInfo(tag: g['tag'] as String, number: g['number'] as String))
            .toList(),
      );
}

class Guide {
  const Guide({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> body;

  factory Guide.fromJson(Map<String, dynamic> json) => Guide(
        id: json['id'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        body: (json['body'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>()
            .toList(),
      );
}

class IntroSection {
  const IntroSection({
    required this.title,
    required this.heading,
    required this.paragraphs,
  });

  final String title;
  final String heading;
  final List<String> paragraphs;

  factory IntroSection.fromJson(Map<String, dynamic> json) => IntroSection(
        title: json['title'] as String,
        heading: json['heading'] as String? ?? json['title'] as String,
        paragraphs: (json['paragraphs'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>()
            .toList(),
      );
}

class IntroData {
  const IntroData({
    required this.author,
    required this.title,
    required this.subtitle,
    required this.sections,
  });

  final String author;
  final String title;
  final String subtitle;
  final List<IntroSection> sections;

  factory IntroData.fromJson(Map<String, dynamic> json) => IntroData(
        author: json['author'] as String? ?? '',
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        sections: (json['sections'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => IntroSection.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class SkillRef {
  const SkillRef({required this.name, required this.desc});

  final String name;
  final String desc;
}

class CharacterInfo {
  const CharacterInfo({
    required this.id,
    required this.name,
    required this.role,
    required this.hpCoef,
    required this.atkCoef,
    required this.talentId,
    required this.skills,
  });

  final String id;
  final String name;
  final String role;
  final double hpCoef;
  final double atkCoef;
  final String talentId;
  final List<SkillRef> skills;

  double get totalCoef => hpCoef + atkCoef;

  factory CharacterInfo.fromJson(Map<String, dynamic> json) => CharacterInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        hpCoef: (json['hpCoef'] as num?)?.toDouble() ?? 0,
        atkCoef: (json['atkCoef'] as num?)?.toDouble() ?? 0,
        talentId: json['talentId'] as String? ?? '',
        skills: (json['skills'] as List<dynamic>? ?? const <dynamic>[])
            .map((s) => SkillRef(
                name: s['name'] as String, desc: s['desc'] as String))
            .toList(),
      );
}

class SkillEntry {
  const SkillEntry({
    required this.id,
    required this.name,
    required this.profession,
    this.grade = '',
    this.loneBook = false,
    required this.power,
    required this.speed,
    this.range = '',
    required this.effect,
    required this.obtain,
    this.sortPierceBlock = '',
    this.sortPierceDodge = '',
    this.sortCrit = '',
    this.sortCritDamage = '',
    this.effects = const <String>[],
  });

  final String id;
  final String name;
  final String profession;
  final String grade;
  final bool loneBook;
  final int power;
  final int speed;
  final String range;
  final String effect;
  final String obtain;
  /// 暴击率（如「10%」）
  final String sortCrit;
  /// 暴击倍率（如「150%」）
  final String sortCritDamage;
  /// 破格挡（如「破招」）
  final String sortPierceBlock;
  /// 破闪避（无视对方闪避的概率）
  final String sortPierceDodge;
  /// 特殊效果列表，每条为「标题：作用」
  final List<String> effects;

  factory SkillEntry.fromJson(Map<String, dynamic> json) => SkillEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        profession: json['profession'] as String,
        grade: json['grade'] as String? ?? '',
        loneBook: json['loneBook'] as bool? ?? false,
        power: json['power'] as int? ?? 0,
        speed: json['speed'] as int? ?? 0,
        range: json['range'] as String? ?? '',
        effect: json['effect'] as String,
        obtain: json['obtain'] as String,
        sortCrit: json['sortCrit'] as String? ?? '',
        sortCritDamage: json['sortCritDamage'] as String? ?? '',
        sortPierceBlock: json['sortPierceBlock'] as String? ?? '',
        sortPierceDodge: json['sortPierceDodge'] as String? ?? '',
        effects: (json['effects'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>()
            .toList(),
      );
}

class SearchEntry {
  const SearchEntry({
    required this.id,
    required this.title,
    required this.tag,
    required this.body,
  });

  final String id;
  final String title;
  final String tag;
  final List<String> body;

  factory SearchEntry.fromJson(Map<String, dynamic> json) => SearchEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        tag: json['tag'] as String? ?? '',
        body: (json['body'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>()
            .toList(),
      );
}

class Changelog {
  const Changelog({
    required this.id,
    required this.version,
    required this.title,
    required this.date,
    required this.source,
    required this.items,
  });

  final String id;
  final String version;
  final String title;
  final String date;
  final String source;
  final List<String> items;

  factory Changelog.fromJson(Map<String, dynamic> json) => Changelog(
        id: json['id'] as String,
        version: json['version'] as String,
        title: json['title'] as String,
        date: json['date'] as String? ?? '',
        source: json['source'] as String? ?? '',
        items: (json['items'] as List<dynamic>? ?? const <dynamic>[])
            .cast<String>()
            .toList(),
      );
}

class AvoidGuideItem {
  const AvoidGuideItem({
    required this.title,
    required this.subtitle,
    required this.warning,
    required this.body,
  });

  final String title;
  final String subtitle;
  final bool warning;
  final String body;

  factory AvoidGuideItem.fromJson(Map<String, dynamic> json) =>
      AvoidGuideItem(
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        warning: json['warning'] as bool? ?? false,
        body: json['body'] as String,
      );
}

class AvoidGuide {
  const AvoidGuide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.ps,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final String ps;
  final List<AvoidGuideItem> items;

  factory AvoidGuide.fromJson(Map<String, dynamic> json) => AvoidGuide(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        ps: json['ps'] as String? ?? '',
        items: (json['items'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => AvoidGuideItem.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class FormulaNote {
  const FormulaNote({required this.label, required this.text});

  final String label;
  final String text;

  factory FormulaNote.fromJson(Map<String, dynamic> json) => FormulaNote(
        label: json['label'] as String? ?? '',
        text: json['text'] as String? ?? '',
      );
}

class FormulaEntry {
  const FormulaEntry({
    required this.id,
    required this.title,
    required this.materials,
    this.notes = const <FormulaNote>[],
  });

  final String id;
  final String title;
  final String materials;
  final List<FormulaNote> notes;

  factory FormulaEntry.fromJson(Map<String, dynamic> json) => FormulaEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        materials: json['materials'] as String? ?? '',
        notes: (json['notes'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => FormulaNote.fromJson(e as Map<String, dynamic>))
            .where((n) => n.text.isNotEmpty)
            .toList(),
      );
}

class FormulaFile {
  const FormulaFile({
    required this.file,
    required this.title,
    required this.subtitle,
    required this.entries,
  });

  final String file;
  final String title;
  final String subtitle;
  final List<FormulaEntry> entries;

  factory FormulaFile.fromJson(String file, Map<String, dynamic> json) =>
      FormulaFile(
        file: file,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String? ?? '',
        entries: (json['entries'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => FormulaEntry.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class TitleEntry {
  const TitleEntry({
    required this.id,
    required this.name,
    required this.desc,
    required this.category,
  });

  final String id;
  final String name;
  final String desc;
  final String category;

  factory TitleEntry.fromJson(Map<String, dynamic> json) => TitleEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        desc: json['desc'] as String? ?? '',
        category: json['category'] as String? ?? '其他',
      );
}

class NeigongEntry {
  const NeigongEntry({
    required this.id,
    required this.name,
    required this.grade,
    required this.rows,
    this.effects = const [],
    this.sortHp = 0,
    this.sortAtk = 0,
    this.sortDamageReduction = 0,
  });

  final String id;
  final String name;
  final String grade;
  final List<(String, String)> rows;

  // 内功效果按条：效果名 → 效果描述。
  final List<(String, String)> effects;

  // 排序用：从内功效果文本预提取的百分比数值（气血/攻击/免伤），无对应加成为 0。
  final int sortHp;
  final int sortAtk;
  final int sortDamageReduction;

  /// 展开行：内功效果按条（效果名、效果描述），再接其余行（如获取）。
  List<(String, String)> get effectRows {
    if (effects.isEmpty) return rows;
    return [
      for (final (label, value) in effects) (label, value),
      for (final (label, value) in rows)
        if (label != '内功效果') (label, value),
    ];
  }

  factory NeigongEntry.fromJson(Map<String, dynamic> json) => NeigongEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        grade: json['grade'] as String? ?? '中阶',
        rows: (json['rows'] as List<dynamic>? ?? const <dynamic>[])
            .map((r) => (
                  r['label'] as String,
                  r['value'] as String? ?? '',
                ))
            .toList(),
        effects: (json['effects'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => (
                  (e as Map<String, dynamic>)['label'] as String? ?? '',
                  e['value'] as String? ?? '',
                ))
            .toList(),
        sortHp: json['sortHp'] as int? ?? 0,
        sortAtk: json['sortAtk'] as int? ?? 0,
        sortDamageReduction: json['sortDamageReduction'] as int? ?? 0,
      );
}

class EquipmentStat {
  final String type;
  final num value;
  final String format;

  const EquipmentStat({
    required this.type,
    required this.value,
    required this.format,
  });

  factory EquipmentStat.fromJson(Map<String, dynamic> json) => EquipmentStat(
        type: json['type'] as String,
        value: json['value'] as num,
        format: json['format'] as String? ?? 'flat',
      );

  String get display => format == 'percent' ? '$value%$type' : '$value$type';
}

class EquipmentEntry {
  const EquipmentEntry({
    required this.id,
    required this.name,
    required this.slot,
    this.grade = '',
    this.mainStat,
    this.subStats = const <EquipmentStat>[],
    this.forgeStats = const <EquipmentStat>[],
    required this.rows,
  });

  final String id;
  final String name;
  final String slot;
  final String grade;
  final EquipmentStat? mainStat;
  final List<EquipmentStat> subStats;
  final List<EquipmentStat> forgeStats;
  final List<(String, String)> rows;

  String get statTag => [
        if (grade.isNotEmpty) grade,
        if (mainStat != null) mainStat!.display,
        ...subStats.map((s) => s.display),
      ].join('·');

  factory EquipmentEntry.fromJson(Map<String, dynamic> json) =>
      EquipmentEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        slot: json['slot'] as String? ?? '其他',
        grade: json['grade'] as String? ?? '',
        mainStat: json['mainStat'] == null
            ? null
            : EquipmentStat.fromJson(json['mainStat'] as Map<String, dynamic>),
        subStats: (json['subStats'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => EquipmentStat.fromJson(e as Map<String, dynamic>))
            .toList(),
        forgeStats: (json['forgeStats'] as List<dynamic>? ?? const <dynamic>[])
            .map((e) => EquipmentStat.fromJson(e as Map<String, dynamic>))
            .toList(),
        rows: (json['rows'] as List<dynamic>? ?? const <dynamic>[])
            .map((r) => (
                  r['label'] as String,
                  r['value'] as String? ?? '',
                ))
            .toList(),
      );
}

class FilterOptions {
  const FilterOptions({
    this.professions = const [],
    this.grades = const [],
    this.slots = const [],
    this.categories = const [],
    this.characterSorts = const [],
    this.skillSorts = const [],
    this.neigongSorts = const [],
    this.maps = const [],
    this.types = const [],
    this.versions = const [],
    this.allMapLabel = '全部地图',
    this.allTypeLabel = '全部类型',
  });

  final List<String> professions;
  final List<String> grades;
  final List<String> slots;

  /// 页面级筛选配置：下拉选项列表与排序方式。
  final List<String> categories;
  final List<String> characterSorts;
  final List<String> skillSorts;
  final List<String> neigongSorts;
  final List<String> maps;
  final List<String> types;
  final List<String> versions;
  final String allMapLabel;
  final String allTypeLabel;

  factory FilterOptions.fromJson(Map<String, dynamic> json) => FilterOptions(
        professions: (json['professions'] as List<dynamic>? ?? const [])
            .cast<String>(),
        grades: (json['grades'] as List<dynamic>? ?? const []).cast<String>(),
        slots: (json['slots'] as List<dynamic>? ?? const []).cast<String>(),
        categories: (json['categories'] as List<dynamic>? ?? const [])
            .cast<String>(),
        characterSorts: (json['characterSorts'] as List<dynamic>? ?? const [])
            .cast<String>(),
        skillSorts: (json['skillSorts'] as List<dynamic>? ?? const [])
            .cast<String>(),
        neigongSorts: (json['neigongSorts'] as List<dynamic>? ?? const [])
            .cast<String>(),
        maps: (json['maps'] as List<dynamic>? ?? const []).cast<String>(),
        types: (json['types'] as List<dynamic>? ?? const []).cast<String>(),
        versions: (json['versions'] as List<dynamic>? ?? const [])
            .cast<String>(),
        allMapLabel: json['allMapLabel'] as String? ?? '全部地图',
        allTypeLabel: json['allTypeLabel'] as String? ?? '全部类型',
      );
}

class CraftEntry {
  const CraftEntry({
    required this.id,
    required this.name,
    required this.levelCap,
    required this.scope,
    required this.rows,
  });

  final String id;
  final String name;
  final String levelCap;
  final String scope;
  final List<(String, String)> rows;

  factory CraftEntry.fromJson(Map<String, dynamic> json) => CraftEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        levelCap: json['levelCap'] as String? ?? '',
        scope: json['scope'] as String? ?? '',
        rows: (json['rows'] as List<dynamic>? ?? const <dynamic>[])
            .map((r) => (
                  r['label'] as String,
                  r['value'] as String? ?? '',
                ))
            .toList(),
      );
}

class TalentEntry {
  const TalentEntry({
    required this.id,
    required this.name,
    required this.rows,
  });

  final String id;
  final String name;
  final List<(String, String)> rows;

  factory TalentEntry.fromJson(Map<String, dynamic> json) => TalentEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        rows: (json['rows'] as List<dynamic>? ?? const <dynamic>[])
            .map((r) => (
                  r['label'] as String,
                  r['value'] as String? ?? '',
                ))
            .toList(),
      );
}

class DropItem {
  const DropItem({
    required this.name,
    required this.attribute,
    required this.method,
  });

  final String name;
  final String attribute;
  final String method;

  factory DropItem.fromJson(Map<String, dynamic> json) => DropItem(
        name: json['name'] as String,
        attribute: json['attribute'] as String? ?? '',
        method: json['method'] as String? ?? '',
      );
}

class DropBoss {
  const DropBoss({
    required this.id,
    required this.name,
    required this.drops,
  });

  final String id;
  final String name;
  final List<DropItem> drops;

  factory DropBoss.fromJson(Map<String, dynamic> json) => DropBoss(
        id: json['id'] as String,
        name: json['name'] as String,
        drops: (json['drops'] as List<dynamic>? ?? const <dynamic>[])
            .map((d) => DropItem.fromJson(d as Map<String, dynamic>))
            .toList(),
      );
}

class DungeonDropEntry {
  const DungeonDropEntry({
    required this.id,
    required this.name,
    required this.bosses,
  });

  final String id;
  final String name;
  final List<DropBoss> bosses;

  int get dropCount => bosses.fold(0, (sum, b) => sum + b.drops.length);

  factory DungeonDropEntry.fromJson(Map<String, dynamic> json) =>
      DungeonDropEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        bosses: (json['bosses'] as List<dynamic>? ?? const <dynamic>[])
            .map((b) => DropBoss.fromJson(b as Map<String, dynamic>))
            .toList(),
      );
}

class AppData {
  const AppData({
    required this.meta,
    required this.intro,
    required this.guides,
    required this.characters,
    required this.skills,
    required this.entries,
    required this.chaosTasks,
    required this.changelogs,
    required this.avoidGuide,
    required this.formulas,
    required this.titles,
    required this.neigong,
    required this.equipment,
    required this.crafts,
    required this.talents,
    required this.dungeonDrops,
    required this.mapEntries,
    required this.dataErrors,
    this.filterOptions = const {},
  });

  final SiteMeta meta;
  final IntroData intro;
  final List<Guide> guides;
  final List<CharacterInfo> characters;
  final List<SkillEntry> skills;
  final List<SearchEntry> entries;
  final List<SearchEntry> chaosTasks;
  final List<Changelog> changelogs;
  final AvoidGuide avoidGuide;
  final List<FormulaFile> formulas;
  final List<TitleEntry> titles;
  final List<NeigongEntry> neigong;
  final List<EquipmentEntry> equipment;
  final List<CraftEntry> crafts;
  final List<TalentEntry> talents;
  final List<DungeonDropEntry> dungeonDrops;
  final List<MapEntry> mapEntries;

  /// 每个解析失败的文件一条「文件名：原因」，为空表示全部正常。
  final List<String> dataErrors;

  /// 各分类的筛选选项，来源 assets/data/filters.json，与图鉴数据对比筛选。
  final Map<String, FilterOptions> filterOptions;

  static Future<dynamic> _decode(String asset) async {
    final raw = await loadEncryptedAsset(asset);
    if (raw == null) {
      throw StateError('数据完整性校验失败或文件缺失');
    }
    return jsonDecode(raw);
  }

  static Future<List<T>> _decodeList<T>(
    String asset,
    T Function(Map<String, dynamic>) parse,
  ) async {
    final decoded = await _decode(asset) as List<dynamic>;
    return decoded.map((e) => parse(e as Map<String, dynamic>)).toList();
  }

  static Future<T> _loadOr<T>(
    List<String> errors,
    String asset,
    Future<T> Function() load,
    T fallback,
  ) async {
    try {
      return await load();
    } catch (e) {
      errors.add('$asset：${e.toString().split('\n').first}');
      return fallback;
    }
  }

  static Future<AppData> load() async {
    final errors = <String>[];

    final meta = await _loadOr<SiteMeta>(
      errors,
      'meta.json',
      () async => SiteMeta.fromJson(await _decode('meta.json') as Map<String, dynamic>),
      const SiteMeta(title: '手册', subtitle: '', authors: '', groups: []),
    );
    final intro = await _loadOr<IntroData>(
      errors,
      'intro.json',
      () async => IntroData.fromJson(
          await _decode('intro.json') as Map<String, dynamic>),
      const IntroData(
        author: '',
        title: '浊世江湖介绍',
        subtitle: '',
        sections: [],
      ),
    );
    final guides = await _loadOr<List<Guide>>(
      errors,
      'guides.json',
      () => _decodeList('guides.json', Guide.fromJson),
      const [],
    );
    final characters = await _loadOr<List<CharacterInfo>>(
      errors,
      'characters.json',
      () => _decodeList('characters.json', CharacterInfo.fromJson),
      const [],
    );
    final skills = await _loadOr<List<SkillEntry>>(
      errors,
      'skills.json',
      () => _decodeList('skills.json', SkillEntry.fromJson),
      const [],
    );
    final entries = await _loadOr<List<SearchEntry>>(
      errors,
      'entries.json',
      () => _decodeList('entries.json', SearchEntry.fromJson),
      const [],
    );
    final chaosTasks = await _loadOr<List<SearchEntry>>(
      errors,
      'chaos_tasks.json',
      () => _decodeList('chaos_tasks.json', SearchEntry.fromJson),
      const [],
    );
    final changelogs = await _loadOr<List<Changelog>>(
      errors,
      'changelogs.json',
      () => _decodeList('changelogs.json', Changelog.fromJson),
      const [],
    );
    final avoidGuide = await _loadOr<AvoidGuide>(
      errors,
      'avoid_guide.json',
      () async =>
          AvoidGuide.fromJson(await _decode('avoid_guide.json') as Map<String, dynamic>),
      const AvoidGuide(id: '', title: '入坑指南', subtitle: '', ps: '', items: []),
    );
    final formulas = <FormulaFile>[];
    for (final name in const ['recipes.json', 'pills.json']) {
      final key = name.replaceAll(RegExp(r'\.json$'), '');
      formulas.add(
        await _loadOr<FormulaFile>(
          errors,
          name,
          () async => FormulaFile.fromJson(
              key, await _decode(name) as Map<String, dynamic>),
          const FormulaFile(file: '', title: '', subtitle: '', entries: []),
        ),
      );
    }
    final titles = await _loadOr<List<TitleEntry>>(
      errors,
      'titles.json',
      () => _decodeList('titles.json', TitleEntry.fromJson),
      const [],
    );
    final neigong = await _loadOr<List<NeigongEntry>>(
      errors,
      'neigong.json',
      () => _decodeList('neigong.json', NeigongEntry.fromJson),
      const [],
    );
    final equipment = await _loadOr<List<EquipmentEntry>>(
      errors,
      'equipment.json',
      () => _decodeList('equipment.json', EquipmentEntry.fromJson),
      const [],
    );
    final crafts = await _loadOr<List<CraftEntry>>(
      errors,
      'crafts.json',
      () => _decodeList('crafts.json', CraftEntry.fromJson),
      const [],
    );
    final talents = await _loadOr<List<TalentEntry>>(
      errors,
      'talents.json',
      () => _decodeList('talents.json', TalentEntry.fromJson),
      const [],
    );
    final dungeonDrops = await _loadOr<List<DungeonDropEntry>>(
      errors,
      'dungeon_drops.json',
      () => _decodeList('dungeon_drops.json', DungeonDropEntry.fromJson),
      const [],
    );
    final mapEntries = await _loadOr<List<MapEntry>>(
      errors,
      'map_entries.json',
      () => _decodeList('map_entries.json', MapEntry.fromJson),
      const [],
    );

    final filterOptions = <String, FilterOptions>{};
    await _loadOr<void>(
      errors,
      'filters.json',
      () async {
        final decoded = await _decode('filters.json') as Map<String, dynamic>;
        decoded.forEach((key, value) {
          filterOptions[key] =
              FilterOptions.fromJson(value as Map<String, dynamic>);
        });
      },
      null,
    );

    return AppData(
      meta: meta,
      intro: intro,
      guides: guides,
      characters: characters,
      skills: skills,
      entries: entries,
      chaosTasks: chaosTasks,
      changelogs: changelogs,
      avoidGuide: avoidGuide,
      formulas: formulas,
      titles: titles,
      neigong: neigong,
      equipment: equipment,
      crafts: crafts,
      talents: talents,
      dungeonDrops: dungeonDrops,
      mapEntries: mapEntries,
      dataErrors: errors,
      filterOptions: filterOptions,
    );
  }
}

class MapEntry {
  const MapEntry({
    required this.id,
    required this.name,
    required this.map,
    required this.type,
    required this.desc,
    required this.location,
    this.materials = '',
    this.effects = const <(String, String)>[],
  });

  final String id;
  final String name;
  final List<String> map;
  final String type;
  final String desc;
  final String location;
  final String materials;
  final List<(String, String)> effects;

  factory MapEntry.fromJson(Map<String, dynamic> json) {
    final desc = json['desc'] as String? ?? '';
    // 兼容三种 location 格式：字符串、{地图名: 坐标}、{地图名: [坐标...]}。
    final rawLocation = json['location'];
    final String location;
    if (rawLocation is Map<String, dynamic>) {
      location = rawLocation.entries.map((e) {
        final value = e.value;
        final text = value is List ? value.join('、') : value.toString();
        return '${e.key}$text';
      }).join('、');
    } else {
      location = rawLocation?.toString() ?? '';
    }
    final parsedEffects = (json['effects'] as List<dynamic>? ?? const <dynamic>[])
        .map((e) => e is Map<String, dynamic>
            ? (e['label'] as String? ?? '', e['value'] as String? ?? '')
            : ('', (e ?? '').toString()))
        .where((pair) => pair.$1.isNotEmpty || pair.$2.isNotEmpty)
        .toList();
    // 兼容旧数据：无 effects 时用 desc（再空则用 location）补一条介绍。
    final effectiveEffects = <(String, String)>[];
    if (parsedEffects.isNotEmpty) {
      effectiveEffects.addAll(parsedEffects);
    } else if (desc.isNotEmpty) {
      effectiveEffects.add(('描述', desc));
    } else if (location.isNotEmpty) {
      effectiveEffects.add(('位置', location));
    }
    return MapEntry(
      id: json['id'] as String,
      name: json['name'] as String,
      map: (json['map'] as List<dynamic>? ?? <dynamic>[json['map']])
          .cast<String>(),
      type: json['type'] as String,
      desc: desc,
      location: location,
      materials: json['materials'] as String? ?? '',
      effects: effectiveEffects,
    );
  }
}

class AppDataScope extends InheritedWidget {
  const AppDataScope({super.key, required this.data, required super.child});

  final AppData data;

  static AppData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppDataScope>()!.data;

  @override
  bool updateShouldNotify(AppDataScope oldWidget) => data != oldWidget.data;
}
