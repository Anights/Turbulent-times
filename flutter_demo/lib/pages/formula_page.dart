import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class FormulaPage extends StatefulWidget {
  const FormulaPage({super.key, required this.file});

  final String file;

  @override
  State<FormulaPage> createState() => _FormulaPageState();
}

class _FormulaPageState extends State<FormulaPage> {
  final Set<String> _expanded = <String>{};

  void _toggle(String id) {
    setState(() {
      if (!_expanded.remove(id)) _expanded.add(id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final FormulaFile file = data.formulas.where((f) => f.file == widget.file).firstOrNull ??
        const FormulaFile(file: '', title: '', subtitle: '', entries: []);
    final entries = file.entries;
    final icon = widget.file == 'pills' ? Icons.medication_outlined : Icons.restaurant_outlined;
    final iconBg =
        widget.file == 'pills' ? const Color(0xFFF8E7ED) : const Color(0xFFF6ECD7);
    final iconFg =
        widget.file == 'pills' ? const Color(0xFFB0486E) : achievementGold;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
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
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconFg, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          file.title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          file.subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: sub,
                          ),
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
                  ],
                ),
              ),
            ),
            if (entries.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text(
                      '数据文件尚无条目',
                      style: TextStyle(fontSize: 14, color: sub),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FormulaEntryCard(
                        title: entry.title,
                        materials: entry.materials,
                        notes: entry.notes,
                        favoriteId: '${widget.file}:${entry.id}',
                        expanded: _expanded.contains(entry.id),
                        onToggle: () => _toggle(entry.id),
                      ),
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
