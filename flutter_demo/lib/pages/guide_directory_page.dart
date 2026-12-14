import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'guide_pages.dart';
import 'avoid_guide_page.dart';
import 'changelog_page.dart';
import 'formula_page.dart';
import 'original_search_page.dart';

class _DirectoryEntry {
  const _DirectoryEntry(this.icon, this.bg, this.fg, this.guideId);

  final IconData icon;
  final Color bg;
  final Color fg;
  final String guideId;
}

const _entries = <_DirectoryEntry>[
  _DirectoryEntry(Icons.warning_amber_rounded, Color(0xFFF7E3DC),
      Color(0xFFA03A2E), 'avoid-guide'),
  _DirectoryEntry(
      Icons.search, Color(0xFFF7E3DC), Color(0xFFA03A2E), 'original-search'),
  _DirectoryEntry(Icons.restaurant_outlined, Color(0xFFF6ECD7),
      Color(0xFFA8801E), 'recipes'),
  _DirectoryEntry(
      Icons.medication_outlined, Color(0xFFF8E7ED), Color(0xFFB0486E), 'pills'),
  _DirectoryEntry(Icons.rate_review_outlined, Color(0xFFF6ECD7),
      Color(0xFFA8801E), 'skill-rating'),
  _DirectoryEntry(
      Icons.info_outline, Color(0xFFEFECE6), Color(0xFF7A746C), 'changelog'),
  _DirectoryEntry(Icons.sync_outlined, Color(0xFFF7E3DC), Color(0xFFA03A2E),
      'enlightenment-exchange'),
  if (false)
    _DirectoryEntry(Icons.calculate_outlined, Color(0xFFE7EDF5),
        Color(0xFF3D5C8C), 'stat-calc'),
];

class GuideDirectoryPage extends StatelessWidget {
  const GuideDirectoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
          children: [
            const Text(
              '攻略目录',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 12),
              color: cardBorder,
            ),
            for (final (i, entry) in _entries.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              _directoryCard(context, data, entry),
            ],
          ],
        ),
      ),
    );
  }

  Widget _directoryCard(
    BuildContext context,
    AppData data,
    _DirectoryEntry entry,
  ) {
    if (entry.guideId == 'recipes' || entry.guideId == 'pills') {
      return ListCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FormulaPage(file: entry.guideId),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: entry.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: entry.fg, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final file in data.formulas)
                      if (file.file == entry.guideId) ...[
                        Text(
                          file.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          file.subtitle,
                          style: TextStyle(fontSize: 12, color: sub),
                        ),
                      ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: sub, size: 20),
            ],
          ),
        ),
      );
    }
    if (entry.guideId == 'avoid-guide') {
      return ListCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AvoidGuidePage(),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: entry.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: entry.fg, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.avoidGuide.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.avoidGuide.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: sub),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: sub, size: 20),
            ],
          ),
        ),
      );
    }
    if (entry.guideId == 'changelog') {
      return ListCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ChangelogPage(),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: entry.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: entry.fg, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '更新日志',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '按版本倒序查看游戏更新内容。',
                      style: TextStyle(fontSize: 12, color: sub),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: sub, size: 20),
            ],
          ),
        ),
      );
    }
    if (entry.guideId == 'original-search') {
      return ListCard(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const OriginalSearchPage(),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: entry.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(entry.icon, color: entry.fg, size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '原版攻略检索',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      '原版攻略任务、NPC、地点和关键词。',
                      style: TextStyle(fontSize: 12, color: sub),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: sub, size: 20),
            ],
          ),
        ),
      );
    }
    final guide = data.guides.where((g) => g.id == entry.guideId).firstOrNull;
    if (guide == null) {
      return const SizedBox.shrink();
    }
    return ListCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GuideDetailPage(guide: guide),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: entry.bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(entry.icon, color: entry.fg, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    guide.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    guide.summary,
                    style: TextStyle(fontSize: 12, color: sub),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: sub, size: 20),
          ],
        ),
      ),
    );
  }
}
