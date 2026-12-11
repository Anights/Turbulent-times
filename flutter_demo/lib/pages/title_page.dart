import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/titles_store.dart';
import '../ui/theme.dart';

class TitlePage extends StatefulWidget {
  const TitlePage({super.key});

  @override
  State<TitlePage> createState() => _TitlePageState();
}

class _TitlePageState extends State<TitlePage> {
  String _query = '';
  String _category = '全部分类';
  String _status = '全部状态';

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final store = TitlesScope.of(context);
    final titles = data.titles;
    final categories = titles.map((t) => t.category).toSet().toList();
    final query = _query.trim();

    bool statusOf(String id) => store.isUnlocked(id);
    final filtered = titles.where((t) {
      if (_category != '全部分类' && t.category != _category) return false;
      if (_status == '已收集' && !statusOf(t.id)) return false;
      if (_status == '未收集' && statusOf(t.id)) return false;
      if (query.isNotEmpty &&
          !t.name.contains(query) &&
          !t.desc.contains(query)) {
        return false;
      }
      return true;
    }).toList();
    final unlockedCount = titles.where((t) => statusOf(t.id)).length;
    final progress =
        titles.isEmpty ? 0.0 : unlockedCount / titles.length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        '称号橱窗',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '$unlockedCount / ${titles.length} 已收集',
                        style: const TextStyle(fontSize: 14, color: sub),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: BackButton(color: primary),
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
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${(progress * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: '搜索名称、获取途径',
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _dropdown(
                          label: _category == '全部分类'
                              ? '全部分类'
                              : '$_category · '
                                  '${titles.where((t) => t.category == _category).where((t) => statusOf(t.id)).length}'
                                  '/${titles.where((t) => t.category == _category).length}',
                          value: _category,
                          options: ['全部分类', ...categories],
                          onChanged: (value) =>
                              setState(() => _category = value),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _dropdown(
                          label: _status,
                          value: _status,
                          options: const [
                            '全部状态',
                            '已收集',
                            '未收集',
                          ],
                          onChanged: (value) => setState(() => _status = value),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${filtered.length} 项 · 勾选左侧方框标记为已收集',
                      style: const TextStyle(fontSize: 13, color: sub),
                    ),
                  ),
                  Container(
                    height: 1,
                    color: cardBorder,
                    margin: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  for (final (i, title) in filtered.indexed) ...[
                    if (i > 0) const SizedBox(height: 4),
                    _titleRow(title, statusOf(title.id)),
                    if (i < filtered.length - 1)
                      Container(height: 1, color: cardBorder),
                  ],
                  if (filtered.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          '没有匹配的称号',
                          style: TextStyle(fontSize: 14, color: sub),
                        ),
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
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F1EA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: cardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, color: primary),
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option,
                child: Text(
                  option,
                  style: const TextStyle(fontSize: 15, color: ink),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _titleRow(TitleEntry title, bool unlocked) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Checkbox(
            value: unlocked,
            onChanged: (_) =>
                TitlesScope.of(context).toggle(title.id),
            activeColor: primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: unlocked ? ink : sub,
                      ),
                    ),
                    if (unlocked) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.check_circle,
                        size: 16,
                        color: primary,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${title.category} · ${title.desc}',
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
