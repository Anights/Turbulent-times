import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/titles_store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class TitlePage extends StatefulWidget {
  const TitlePage({super.key});

  @override
  State<TitlePage> createState() => _TitlePageState();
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

class _TitlePageState extends State<TitlePage> {
  static const _statuses = ['全部状态', '已收集', '未收集'];

  String _query = '';
  String _category = '全部分类';
  String _status = '全部状态';
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final store = TitlesScope.of(context);
    final titles = data.titles;
    final categories =
        data.filterOptions['称号橱窗']?.categories ?? const <String>[];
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
    final progress = titles.isEmpty ? 0.0 : unlockedCount / titles.length;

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
                          '称号橱窗',
                          style: TextStyle(
                            fontSize: 22,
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
                        hintText: '搜索名称、获取途径',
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
                            options: ['全部分类', ...categories],
                            display: (v) => v,
                            onChanged: (value) =>
                                setState(() => _category = value),
                            buttonPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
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
                      '没有匹配的称号',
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
                        _titleRow(filtered[i], statusOf(filtered[i].id)),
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

  Widget _titleRow(TitleEntry title, bool unlocked) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: Checkbox(
            value: unlocked,
            onChanged: (_) => TitlesScope.of(context).toggle(title.id),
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
                  title.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: unlocked ? ink : sub,
                  ),
                ),
                const SizedBox(height: 3),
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
