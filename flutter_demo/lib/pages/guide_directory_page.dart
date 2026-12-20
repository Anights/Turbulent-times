import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'guide_pages.dart';
import 'avoid_guide_page.dart';
import 'changelog_page.dart';
import 'chaos_tasks_page.dart';
import 'formula_page.dart';
import 'original_search_page.dart';
import 'skill_rating_page.dart';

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
  _DirectoryEntry(
      Icons.search, Color(0xFFF7E3DC), Color(0xFFA03A2E), 'chaos-tasks'),
  _DirectoryEntry(Icons.restaurant_outlined, Color(0xFFF6ECD7),
      Color(0xFFA8801E), 'recipes'),
  _DirectoryEntry(
      Icons.medication_outlined, Color(0xFFF8E7ED), Color(0xFFB0486E), 'pills'),
  _DirectoryEntry(Icons.rate_review_outlined, Color(0xFFF6ECD7),
      Color(0xFFA8801E), 'skill-rating'),
  _DirectoryEntry(
      Icons.info_outline, Color(0xFFEFECE6), Color(0xFF7A746C), 'changelog'),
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
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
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
    Widget card({
      required String title,
      required String subtitle,
      required VoidCallback onTap,
    }) {
      return EntryCard(
        icon: entry.icon,
        iconBg: entry.bg,
        iconColor: entry.fg,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
      );
    }

    if (entry.guideId == 'recipes' || entry.guideId == 'pills') {
      final file = data.formulas
          .where((f) => f.file == entry.guideId)
          .firstOrNull;
      return card(
        title: file?.title ?? '',
        subtitle: file?.subtitle ?? '',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => FormulaPage(file: entry.guideId),
          ),
        ),
      );
    }
    if (entry.guideId == 'avoid-guide') {
      return card(
        title: data.avoidGuide.title,
        subtitle: data.avoidGuide.subtitle,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AvoidGuidePage(),
          ),
        ),
      );
    }
    if (entry.guideId == 'changelog') {
      return card(
        title: '更新日志',
        subtitle: '按版本倒序查看游戏更新内容。',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ChangelogPage(),
          ),
        ),
      );
    }
    if (entry.guideId == 'original-search') {
      return card(
        title: '原版攻略检索',
        subtitle: '原版攻略任务、NPC、地点和关键词。',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const OriginalSearchPage(),
          ),
        ),
      );
    }
    if (entry.guideId == 'skill-rating') {
      final guide = data.guides.where((g) => g.id == entry.guideId).firstOrNull;
      return card(
        title: guide?.title ?? '',
        subtitle: guide?.summary ?? '',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const SkillRatingPage(),
          ),
        ),
      );
    }
    if (entry.guideId == 'chaos-tasks') {
      return card(
        title: '浊世任务攻略',
        subtitle: '浊世任务、NPC、地点和关键词。',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ChaosTasksPage(),
          ),
        ),
      );
    }
    final guide = data.guides.where((g) => g.id == entry.guideId).firstOrNull;
    if (guide == null) {
      return const SizedBox.shrink();
    }
    return card(
      title: guide.title,
      subtitle: guide.summary,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GuideDetailPage(guide: guide),
        ),
      ),
    );
  }
}
