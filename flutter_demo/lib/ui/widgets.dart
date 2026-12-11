import 'package:flutter/material.dart';

import '../data/favorites.dart';
import 'theme.dart';

class FilterRow extends StatelessWidget {
  const FilterRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(option),
                selected: option == selected,
                onSelected: (_) => onSelected(option),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
    );
  }
}

class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: cardBorder),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: child,
      ),
    );
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.id, this.compact = false});

  final String id;

  /// 紧凑模式：固定 24x24 触控区、20px 图标，与其他行内图标对齐。
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final store = FavoritesScope.of(context);
    final marked = store.contains(id);
    if (compact) {
      return SizedBox(
        width: 24,
        height: 24,
        child: IconButton(
          padding: EdgeInsets.zero,
          iconSize: 20,
          visualDensity: VisualDensity.compact,
          icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
          color: marked ? primary : sub,
          tooltip: marked ? '取消收藏' : '收藏',
          onPressed: () => store.toggle(id),
        ),
      );
    }
    return IconButton(
      icon: Icon(marked ? Icons.bookmark : Icons.bookmark_border),
      color: marked ? primary : sub,
      tooltip: marked ? '取消收藏' : '收藏',
      onPressed: () => store.toggle(id),
    );
  }
}
