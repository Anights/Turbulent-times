import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/favorites.dart';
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
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BackButton(color: primary),
            ),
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
              margin: const EdgeInsets.symmetric(vertical: 14),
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
                    return _entryCard(entries[index]);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _compactFavorite(String id) {
    final store = FavoritesScope.of(context);
    final marked = store.contains(id);
    return SizedBox(
      width: 24,
      height: 24,
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border, size: 20),
        color: marked ? primary : sub,
        tooltip: marked ? '取消收藏' : '收藏',
        onPressed: () => store.toggle(id),
      ),
    );
  }

  Widget _entryCard(FormulaEntry entry) {
    final open = _expanded.contains(entry.id);
    final hasEffect = entry.effect.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListCard(
        onTap: hasEffect ? () => _toggle(entry.id) : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                entry.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: ink,
                                ),
                              ),
                            ),
                            if (hasEffect) ...[
                              const SizedBox(width: 6),
                              AnimatedRotation(
                                turns: open ? 0.5 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: sub,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          entry.materials,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _compactFavorite('${widget.file}:${entry.id}'),
                ],
              ),
              if (hasEffect && open) ...[
                Container(
                  height: 1,
                  color: cardBorder,
                  margin: const EdgeInsets.symmetric(vertical: 10),
                ),
                const Text(
                  '效果',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: achievementGold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  entry.effect,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.7,
                    color: ink,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
