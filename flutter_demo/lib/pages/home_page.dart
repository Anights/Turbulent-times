import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../data/app_data.dart';
import '../data/titles_store.dart';
import '../data/update_service.dart';
import '../update/update_dialog.dart';
import 'data_error_page.dart';
import 'avoid_guide_page.dart';
import 'favorites_page.dart';
import 'game_intro_page.dart';
import 'guide_pages.dart';
import 'title_page.dart';
import 'collection_page.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onOpenCompendium});

  final void Function(String category, {String? expandId}) onOpenCompendium;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // ignore: unused_field
  String _syncStatus = '数据已是最新';
  bool _checking = false;
  Timer? _copyCooldown;

  // ignore: unused_element
  Future<void> _checkUpdate() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _syncStatus = '检查中…';
    });
    final (updated, message) = await DataUpdateService.checkAndApply();
    if (!mounted) return;
    setState(() {
      _checking = false;
      _syncStatus = updated ? '数据已更新' : '数据已是最新';
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _copyCooldown?.cancel();
    super.dispose();
  }

  void _copy(String number) {
    if (_copyCooldown?.isActive ?? false) return;
    _copyCooldown = Timer(const Duration(milliseconds: 600), () {});
    Clipboard.setData(ClipboardData(text: number));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '已复制 $number',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Colors.white),
          ),
          duration: const Duration(milliseconds: 900),
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          backgroundColor: const Color(0xCC3A3A3A),
          shape: const StadiumBorder(),
          margin: const EdgeInsets.symmetric(horizontal: 60, vertical: 12),
        ),
      );
  }

  void _openGuide(Guide guide) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => GuideDetailPage(guide: guide),
    ));
  }

  Guide _guideOrFallback(BuildContext context, String id) {
    final data = AppDataScope.of(context);
    return data.guides.where((g) => g.id == id).firstOrNull ??
        data.guides.first;
  }

  void _openFavorites() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(
            builder: (_) =>
                FavoritesPage(onOpenCompendium: widget.onOpenCompendium)));
  }

  void _openAchievements() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const TitlePage()));
  }

  void _openCollection() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const CollectionPage()));
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final meta = data.meta;
    final entries = <(IconData, Color, Color, String, String, VoidCallback)>[
      (
        Icons.warning_amber_rounded,
        const Color(0xFFF7E3DC),
        const Color(0xFFA03A2E),
        '入坑指南',
        '开局选择、版本特色，专为新手入坑准备的攻略。',
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const AvoidGuidePage()),
        ),
      ),
      (
        Icons.info_outline,
        const Color(0xFFF8E7ED),
        primary,
        data.intro.title,
        '游戏特色、版本机制和玩法介绍。',
        () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const GameIntroPage()),
        ),
      ),
      if (false) ...[
        (
          Icons.article_outlined,
          const Color(0xFFE7EDF5),
          const Color(0xFF3D5C8C),
          '数值计算详情',
          '基础数值、生命、任督、攻击、面板属性与回复',
          () => _openGuide(_guideOrFallback(context, 'stat-calc')),
        ),
      ],
      (
        Icons.menu_book_outlined,
        const Color(0xFFEDF1E7),
        const Color(0xFF5A7A3A),
        '角色图鉴',
        '${data.characters.length}位角色·${data.skills.length}门武学',
        () => widget.onOpenCompendium('角色'),
      ),
      (
        Icons.auto_stories_outlined,
        const Color(0xFFF6ECD7),
        const Color(0xFFA8801E),
        '武学图鉴',
        '效果说明、获取途径与职业筛选',
        () => widget.onOpenCompendium('武学'),
      ),
      (
        Icons.star_outlined,
        const Color(0xFFF3E8FF),
        const Color(0xFF7B2CBF),
        '天赋图鉴',
        '${data.talents.length} 条天赋',
        () => widget.onOpenCompendium('天赋'),
      ),
      (
        Icons.favorite_border,
        const Color(0xFFF8E7ED),
        const Color(0xFFB0486E),
        '我的收藏',
        '已收藏的攻略与图鉴条目',
        _openFavorites,
      ),
      (
        Icons.emoji_events_outlined,
        const Color(0xFFF6ECD7),
        achievementGold,
        '称号橱窗',
        '${data.titles.where((t) => TitlesScope.of(context).isUnlocked(t.id)).length} / ${data.titles.length} 已收集',
        _openAchievements,
      ),
      (
        Icons.library_books_outlined,
        const Color(0xFFE8EEF6),
        const Color(0xFF4A6FA5),
        '收集记录',
        '武学、内功与装备收集进度',
        _openCollection,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          children: [
            if (data.dataErrors.isNotEmpty) ...[
              ListCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DataErrorPage(errors: data.dataErrors),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFA03A2E),
                        size: 22,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '部分数据文件解析失败，对应板块暂不显示，点此查看详情',
                          style: TextStyle(fontSize: 13, color: ink),
                        ),
                      ),
                      Icon(Icons.chevron_right, color: sub, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meta.title,
                        style: const TextStyle(
                          fontSize: 26,
                          height: 1.2,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                    ),
                    // 数据更新入口暂时隐藏：逻辑保留（_checkUpdate），需要时恢复此按钮
                    // const SizedBox(width: 12),
                    // OutlinedButton(
                    //   onPressed: _checking ? null : _checkUpdate,
                    //   style: OutlinedButton.styleFrom(
                    //     foregroundColor: primary,
                    //     side: const BorderSide(color: primary, width: 1.2),
                    //     shape: RoundedRectangleBorder(
                    //       borderRadius: BorderRadius.circular(8),
                    //     ),
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 14,
                    //       vertical: 8,
                    //     ),
                    //     minimumSize: const Size(0, 0),
                    //     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    //   ),
                    //   child: const Text(
                    //     '检查数据更新',
                    //     style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    //   ),
                    // ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () => checkAndShowUpdate(context, manual: true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: const BorderSide(color: primary, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        '检查App更新',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meta.subtitle,
                        style: const TextStyle(fontSize: 13, color: sub),
                      ),
                    ),
                    // 数据更新状态小字暂时隐藏：逻辑保留（_syncStatus），需要时恢复
                    // Text(
                    //   _syncStatus,
                    //   style: const TextStyle(fontSize: 13, color: sub),
                    // ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final group in meta.groups) _groupCard(group.tag, group.number),
              ],
            ),
            const SizedBox(height: 8),
            Text(meta.authors,
                style: const TextStyle(fontSize: 12, color: sub)),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: cardBorder,
            ),
            for (final (i, entry) in entries.indexed) ...[
              if (i > 0) const SizedBox(height: 6),
              EntryCard(
                icon: entry.$1,
                iconBg: entry.$2,
                iconColor: entry.$3,
                title: entry.$4,
                subtitle: entry.$5,
                onTap: entry.$6,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _groupCard(String tag, String number) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        onTap: () => _copy(number),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tag,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  number,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Text('复制', style: TextStyle(fontSize: 12, color: sub)),
            ],
          ),
        ),
      ),
    );
  }
}
