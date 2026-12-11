import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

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
    required this.bio,
    required this.skills,
  });

  final String id;
  final String name;
  final String role;
  final double hpCoef;
  final double atkCoef;
  final String bio;
  final List<SkillRef> skills;

  double get totalCoef => hpCoef + atkCoef;

  factory CharacterInfo.fromJson(Map<String, dynamic> json) => CharacterInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        hpCoef: (json['hpCoef'] as num?)?.toDouble() ?? 0,
        atkCoef: (json['atkCoef'] as num?)?.toDouble() ?? 0,
        bio: json['bio'] as String? ?? '',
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
    required this.grade,
    required this.power,
    required this.speed,
    required this.effect,
    required this.obtain,
  });

  final String id;
  final String name;
  final String profession;
  final String grade;
  final int power;
  final int speed;
  final String effect;
  final String obtain;

  factory SkillEntry.fromJson(Map<String, dynamic> json) => SkillEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        profession: json['profession'] as String,
        grade: json['grade'] as String? ?? '中阶',
        power: json['power'] as int? ?? 0,
        speed: json['speed'] as int? ?? 0,
        effect: json['effect'] as String,
        obtain: json['obtain'] as String,
      );
}

class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.desc,
    required this.done,
  });

  final String id;
  final String name;
  final String desc;
  final bool done;

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
        id: json['id'] as String,
        name: json['name'] as String,
        desc: json['desc'] as String,
        done: json['done'] as bool? ?? false,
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

class FormulaEntry {
  const FormulaEntry({
    required this.id,
    required this.title,
    required this.materials,
    required this.effect,
  });

  final String id;
  final String title;
  final String materials;
  final String effect;

  factory FormulaEntry.fromJson(Map<String, dynamic> json) => FormulaEntry(
        id: json['id'] as String,
        title: json['title'] as String,
        materials: json['materials'] as String? ?? '',
        effect: json['effect'] as String? ?? '',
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
  });

  final String id;
  final String name;
  final String grade;
  final List<(String, String)> rows;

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
      );
}

class EquipmentEntry {
  const EquipmentEntry({
    required this.id,
    required this.name,
    required this.slot,
    required this.rows,
  });

  final String id;
  final String name;
  final String slot;
  final List<(String, String)> rows;

  factory EquipmentEntry.fromJson(Map<String, dynamic> json) =>
      EquipmentEntry(
        id: json['id'] as String,
        name: json['name'] as String,
        slot: json['slot'] as String? ?? '其他',
        rows: (json['rows'] as List<dynamic>? ?? const <dynamic>[])
            .map((r) => (
                  r['label'] as String,
                  r['value'] as String? ?? '',
                ))
            .toList(),
      );
}

class CraftEntry {
  const CraftEntry({
    required this.id,
    required this.name,
    required this.rows,
  });

  final String id;
  final String name;
  final List<(String, String)> rows;

  factory CraftEntry.fromJson(Map<String, dynamic> json) => CraftEntry(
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
    required this.guides,
    required this.characters,
    required this.skills,
    required this.achievements,
    required this.entries,
    required this.changelogs,
    required this.avoidGuide,
    required this.formulas,
    required this.titles,
    required this.neigong,
    required this.equipment,
    required this.crafts,
    required this.dungeonDrops,
    required this.dataErrors,
  });

  final SiteMeta meta;
  final List<Guide> guides;
  final List<CharacterInfo> characters;
  final List<SkillEntry> skills;
  final List<Achievement> achievements;
  final List<SearchEntry> entries;
  final List<Changelog> changelogs;
  final AvoidGuide avoidGuide;
  final List<FormulaFile> formulas;
  final List<TitleEntry> titles;
  final List<NeigongEntry> neigong;
  final List<EquipmentEntry> equipment;
  final List<CraftEntry> crafts;
  final List<DungeonDropEntry> dungeonDrops;

  /// 每个解析失败的文件一条「文件名：原因」，为空表示全部正常。
  final List<String> dataErrors;

  static Future<dynamic> _decode(String asset) async {
    final raw = await rootBundle.loadString('assets/data/$asset');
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
    final achievements = await _loadOr<List<Achievement>>(
      errors,
      'achievements.json',
      () => _decodeList('achievements.json', Achievement.fromJson),
      const [],
    );
    final entries = await _loadOr<List<SearchEntry>>(
      errors,
      'entries.json',
      () => _decodeList('entries.json', SearchEntry.fromJson),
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
      const AvoidGuide(id: '', title: '避坑指南', subtitle: '', ps: '', items: []),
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
    final dungeonDrops = await _loadOr<List<DungeonDropEntry>>(
      errors,
      'dungeon_drops.json',
      () => _decodeList('dungeon_drops.json', DungeonDropEntry.fromJson),
      const [],
    );

    return AppData(
      meta: meta,
      guides: guides,
      characters: characters,
      skills: skills,
      achievements: achievements,
      entries: entries,
      changelogs: changelogs,
      avoidGuide: avoidGuide,
      formulas: formulas,
      titles: titles,
      neigong: neigong,
      equipment: equipment,
      crafts: crafts,
      dungeonDrops: dungeonDrops,
      dataErrors: errors,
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
