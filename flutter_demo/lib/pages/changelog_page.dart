import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class ChangelogPage extends StatefulWidget {
  const ChangelogPage({super.key});

  @override
  State<ChangelogPage> createState() => _ChangelogPageState();
}

class _ChangelogPageState extends State<ChangelogPage> {
  String _version = '全部版本';

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final logs = data.changelogs;
    final versions = data.filterOptions['更新日志']?.versions ?? const <String>[];
    final selectedVersion = versions.contains(_version) ? _version : '全部版本';
    final selected = selectedVersion == '全部版本'
        ? logs
        : logs.where((l) => l.version == selectedVersion).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              child: Row(
                children: [
                  BackButton(
                    color: primary,
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(32, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    '攻略目录',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFECE6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.info_outline,
                      color: Color(0xFF7A746C),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '更新日志',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '按版本倒序查看游戏更新内容。',
                          style: TextStyle(fontSize: 14, height: 1.5, color: sub),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 1,
              color: cardBorder,
              margin: const EdgeInsets.symmetric(vertical: 8),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
                    const Text(
                      '版本',
                      style: TextStyle(fontSize: 15, color: ink),
                    ),
                    const Spacer(),
                    // 固定宽度：AnimatedDropdown 内部含 Expanded，无界宽度下布局报错。
                    SizedBox(
                      width: 140,
                      child: AnimatedDropdown(
                        value: selectedVersion,
                        options: versions.isEmpty
                            ? const ['全部版本']
                            : versions,
                        display: (v) => v,
                        onChanged: (value) =>
                            setState(() => _version = value),
                        // 收起态保持原原生下拉（透明底、无可见边框、15 号字）；仅展开菜单用图二的米色面板风格。
                        buttonBackgroundColor: Colors.transparent,
                        buttonBorderColor: Colors.transparent,
                        buttonFontSize: 15,
                        buttonIconSize: 24,
                        menuRadius: 18,
                        menuItemFontSize: 17,
                        menuItemPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: selected.isEmpty
                  ? const Center(
                      child: Text(
                        'changelogs.json 尚无数据',
                        style: TextStyle(fontSize: 14, color: sub),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: selected.length,
                      itemExtent: null,
                      itemBuilder: (context, index) {
                        final log = selected[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == selected.length - 1 ? 0 : 12,
                          ),
                          child: _logCard(log),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _logCard(Changelog log) {
    return ListCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '版本 ${log.version}',
              style: const TextStyle(fontSize: 12, color: sub),
            ),
            const SizedBox(height: 4),
            Text(
              log.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${log.date} | ${log.source}',
              style: const TextStyle(fontSize: 12, color: sub),
            ),
            Container(
              height: 1,
              color: cardBorder,
              margin: const EdgeInsets.symmetric(vertical: 10),
            ),
            for (final (i, item) in log.items.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              Text(
                '${i + 1}.$item',
                style: const TextStyle(fontSize: 14, height: 1.7, color: ink),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
