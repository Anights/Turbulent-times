import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  String _query = '';
  String _mapFilter = '';
  String _typeFilter = '';

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final mapFilters = data.filterOptions['地图'] ??
        const FilterOptions();
    final allMapLabel = mapFilters.allMapLabel;
    final allTypeLabel = mapFilters.allTypeLabel;
    final mapAreas = data.mapAreas;
    final resourceTypes = data.resourceTypes;
    final query = _query.trim();

    final effectiveMap =
        mapAreas.any((a) => a.name == _mapFilter) ? _mapFilter : allMapLabel;
    final effectiveType =
        resourceTypes.any((t) => t.name == _typeFilter)
            ? _typeFilter
            : allTypeLabel;

    final filtered = data.mapEntries.where((e) {
      if (effectiveMap != allMapLabel && e.map != effectiveMap) return false;
      if (effectiveType != allTypeLabel && e.type != effectiveType) return false;
      if (query.isNotEmpty &&
          !e.name.contains(query) &&
          !e.desc.contains(query) &&
          !e.location.contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: _BackArrow(),
                          ),
                        ),
                        const Text(
                          '地图',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${filtered.length} / ${data.mapEntries.length} 条',
                          style: const TextStyle(fontSize: 14, color: sub),
                        ),
                      ],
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
                          vertical: 12,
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
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: AnimatedDropdown(
                            value: effectiveMap,
                            options: mapAreas.map((a) => a.name).toList(),
                            display: (v) => v,
                            onChanged: (value) =>
                                setState(() => _mapFilter = value),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AnimatedDropdown(
                            value: effectiveType,
                            options:
                                resourceTypes.map((t) => t.name).toList(),
                            display: (v) => v,
                            onChanged: (value) =>
                                setState(() => _typeFilter = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${filtered.length} 项',
                        style: const TextStyle(fontSize: 13, color: sub),
                      ),
                    ),
                    Container(
                      height: 1,
                      color: cardBorder,
                      margin: const EdgeInsets.symmetric(vertical: 12),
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
                      '没有匹配的条目',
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
                  itemBuilder: (context, index) {
                    return _MapEntryCard(entry: filtered[index]);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 地图条目卡片：样式参考图鉴内功条目（去左红条/S 标/红字），点击标题原地展开/折叠。
/// 展开行显示位置、描述、材料与效果；整卡不显示收藏按钮（保留收藏页跳转入口 MapDetailPage）。
class _MapEntryCard extends StatefulWidget {
  const _MapEntryCard({required this.entry});

  final MapEntry entry;

  @override
  State<_MapEntryCard> createState() => _MapEntryCardState();
}

class _MapEntryCardState extends State<_MapEntryCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final summary = entry.desc.isNotEmpty ? entry.desc : entry.location;
    final expandedRows = <(String, String)>[
      if (entry.location.isNotEmpty) ('位置', entry.location),
      if (entry.desc.isNotEmpty) ('描述', entry.desc),
      if (entry.materials.isNotEmpty) ('材料', entry.materials),
      for (var i = 0; i < entry.effects.length; i++)
        ('效果${i + 1}', entry.effects[i]),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(11, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: ink,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        AnimatedRotation(
                          turns: _expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: const Icon(
                            Icons.keyboard_arrow_down,
                            size: 20,
                            color: sub,
                          ),
                        ),
                      ],
                    ),
                    if (summary.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(
                        summary,
                        style: const TextStyle(fontSize: 12, color: sub),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: Alignment.topCenter,
              child: _expanded && expandedRows.isNotEmpty
                  ? Container(
                      padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
                      child: Column(
                        children: [
                          for (final (i, (label, value))
                              in expandedRows.indexed) ...[
                            if (i > 0)
                              Container(height: 1, color: cardBorder),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
    );
  }
}

/// 保留供“收藏”页地图条目跳转使用；地图本身不展示收藏按钮，故此处无操作项。
class MapDetailPage extends StatelessWidget {
  const MapDetailPage({super.key, required this.entry});

  final MapEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(entry.name),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            entry.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${entry.map} · ${entry.type}',
            style: const TextStyle(fontSize: 14, color: sub),
          ),
          const SizedBox(height: 20),
          const Text(
            '位置',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.location.isEmpty ? '未记录' : entry.location,
            style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
          ),
          const SizedBox(height: 20),
          const Text(
            '描述',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            entry.desc.isEmpty ? '暂无描述' : entry.desc,
            style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
          ),
        ],
      ),
    );
  }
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
