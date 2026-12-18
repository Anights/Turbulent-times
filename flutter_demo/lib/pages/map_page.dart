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
  final Set<String> _expanded = <String>{};

  void _toggle(String id) {
    setState(() {
      if (!_expanded.remove(id)) _expanded.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final mapFilters = data.filterOptions['地图'] ??
        const FilterOptions();
    final allMapLabel = mapFilters.allMapLabel;
    final allTypeLabel = mapFilters.allTypeLabel;
    final mapOptions = mapFilters.maps;
    final resourceTypes = data.resourceTypes;
    final query = _query.trim();

    final effectiveMap =
        mapOptions.contains(_mapFilter) ? _mapFilter : allMapLabel;
    final effectiveType =
        resourceTypes.any((t) => t.name == _typeFilter)
            ? _typeFilter
            : allTypeLabel;

    final filtered = data.mapEntries.where((e) {
      if (effectiveMap != allMapLabel && !e.map.contains(effectiveMap)) {
        return false;
      }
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
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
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
                            options: mapOptions,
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
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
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
                    final entry = filtered[index];
                    return MapEntryCard(
                      entry: entry,
                      expanded: _expanded.contains(entry.id),
                      onToggle: () => _toggle(entry.id),
                    );
                  },
                ),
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
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 11,
        itemBuilder: (context, index) => switch (index) {
          0 => Text(
              entry.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          1 => const SizedBox(height: 8),
          2 => Text(
              '${entry.map.join('、')} · ${entry.type}',
              style: const TextStyle(fontSize: 14, color: sub),
            ),
          3 => const SizedBox(height: 20),
          4 => const Text(
              '位置',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          5 => const SizedBox(height: 6),
          6 => Text(
              entry.location.isEmpty ? '未记录' : entry.location,
              style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
            ),
          7 => const SizedBox(height: 20),
          8 => const Text(
              '描述',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          9 => const SizedBox(height: 6),
          _ => Text(
              entry.desc.isEmpty ? '暂无描述' : entry.desc,
              style: const TextStyle(fontSize: 15, height: 1.7, color: ink),
            ),
        },
      ),
    );
  }
}

