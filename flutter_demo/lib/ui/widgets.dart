import 'package:flutter/material.dart';

import '../data/app_data.dart';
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
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        itemBuilder: (context, index) {
          final option = options[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(option),
              selected: option == selected,
              onSelected: (_) => onSelected(option),
              visualDensity: VisualDensity.compact,
            ),
          );
        },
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
        // 点击后立即 push 新路由会中断 ink 动画，返回后高亮残留呈灰色阴影
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: child,
      ),
    );
  }
}

/// 地图条目卡片：点击标题原地展开/折叠。
/// 展开状态由父级维护，支持同时展开多个条目。
class MapEntryCard extends StatelessWidget {
  const MapEntryCard({
    super.key,
    required this.entry,
    required this.expanded,
    required this.onToggle,
  });

  final MapEntry entry;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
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
              onTap: onToggle,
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
                          turns: expanded ? 0.5 : 0,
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
              child: expanded && expandedRows.isNotEmpty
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
                                  Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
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

class FormulaEntryCard extends StatelessWidget {
  const FormulaEntryCard({
    super.key,
    required this.title,
    required this.materials,
    required this.favoriteId,
    required this.expanded,
    this.notes = const <FormulaNote>[],
    this.onToggle,
  });

  final String title;
  final String materials;
  final String favoriteId;
  final bool expanded;
  final List<FormulaNote> notes;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final store = FavoritesScope.of(context);
    final marked = store.contains(favoriteId);
    final hasNotes = notes.isNotEmpty;

    return ListCard(
      onTap: hasNotes ? onToggle : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                              title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: ink,
                              ),
                            ),
                          ),
                          if (hasNotes) ...[
                            const SizedBox(width: 6),
                            AnimatedRotation(
                              turns: expanded ? 0.5 : 0,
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
                      const SizedBox(height: 4),
                      Text(
                        materials,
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
                SizedBox(
                  width: 24,
                  height: 24,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(marked ? Icons.favorite : Icons.favorite_border, size: 20),
                    color: marked ? primary : sub,
                    tooltip: marked ? '取消收藏' : '收藏',
                    onPressed: () => store.toggle(favoriteId),
                  ),
                ),
              ],
            ),
            if (hasNotes && expanded) ...[
              Container(
                height: 1,
                color: cardBorder,
                margin: const EdgeInsets.only(top: 8),
              ),
              for (final (i, note) in notes.indexed) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.6,
                        color: ink,
                      ),
                      children: [
                        TextSpan(
                          text: note.label,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: achievementGold,
                          ),
                        ),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: SizedBox(width: 10),
                        ),
                        TextSpan(text: note.text),
                      ],
                    ),
                  ),
                ),
                if (i < notes.length - 1)
                  Container(height: 1, color: cardBorder),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class EntryCard extends StatelessWidget {
  const EntryCard({
    super.key,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  static const double height = 64;
  static const double iconSize = 22;
  static const double arrowSize = 22;

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: iconSize),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 12, color: sub),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: sub, size: arrowSize),
            ],
          ),
        ),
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
          icon: Icon(marked ? Icons.favorite : Icons.favorite_border),
          color: marked ? primary : sub,
          tooltip: marked ? '取消收藏' : '收藏',
          onPressed: () => store.toggle(id),
        ),
      );
    }
    return IconButton(
      icon: Icon(marked ? Icons.favorite : Icons.favorite_border),
      color: marked ? primary : sub,
      tooltip: marked ? '取消收藏' : '收藏',
      onPressed: () => store.toggle(id),
    );
  }
}

class AnimatedDropdown extends StatefulWidget {
  const AnimatedDropdown({
    required this.value,
    required this.options,
    required this.display,
    required this.onChanged,
    this.menuRadius,
    this.menuItemFontSize,
    this.menuItemPadding,
    this.buttonBackgroundColor,
    this.buttonBorderColor,
    this.buttonFontSize,
    this.buttonIconSize,
    this.buttonPadding,
  });

  final String value;
  final List<String> options;
  final String Function(String) display;
  final ValueChanged<String> onChanged;

  /// 可选的展开菜单样式覆盖；为 null 时沿用面板默认样式，其他页面不受影响。
  final double? menuRadius;
  final double? menuItemFontSize;
  final EdgeInsetsGeometry? menuItemPadding;

  /// 可选的收起按钮样式覆盖；为 null 时沿用默认米色底样式，其他页面不受影响。
  final Color? buttonBackgroundColor;
  final Color? buttonBorderColor;
  final double? buttonFontSize;
  final double? buttonIconSize;
  final EdgeInsetsGeometry? buttonPadding;

  @override
  State<AnimatedDropdown> createState() => AnimatedDropdownState();
}

class AnimatedDropdownState extends State<AnimatedDropdown> {
  final LayerLink _link = LayerLink();
  final GlobalKey _buttonKey = GlobalKey();
  bool _open = false;
  double _buttonWidth = 0;

  void _toggle() {
    if (_open) {
      Navigator.of(context).pop();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    final box =
        _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _buttonWidth = box.size.width;
    setState(() => _open = true);
    Navigator.of(context)
        .push(_DropdownMenuRoute(
          link: _link,
          width: _buttonWidth,
          options: widget.options,
          value: widget.value,
          display: widget.display,
          onSelect: (v) {
            Navigator.of(context).pop();
            widget.onChanged(v);
          },
          menuRadius: widget.menuRadius,
          menuItemFontSize: widget.menuItemFontSize,
          menuItemPadding: widget.menuItemPadding,
        ))
        .whenComplete(() {
          if (mounted) setState(() => _open = false);
        });
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: OutlinedButton(
        key: _buttonKey,
        onPressed: _toggle,
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: widget.buttonBackgroundColor ??
              const Color(0xFFF9F1EA),
          side: widget.buttonBorderColor != null
              ? BorderSide(color: widget.buttonBorderColor!)
              : BorderSide(color: _open ? primary : cardBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: widget.buttonPadding ??
              const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          minimumSize: const Size(0, 0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.display(widget.value),
                style: TextStyle(
                  fontSize: widget.buttonFontSize ?? 13,
                  color: ink,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            AnimatedRotation(
              turns: _open ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: primary,
                size: widget.buttonIconSize ?? 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownMenuRoute extends PopupRoute<void> {
  _DropdownMenuRoute({
    required this.link,
    required this.width,
    required this.options,
    required this.value,
    required this.display,
    required this.onSelect,
    this.menuRadius,
    this.menuItemFontSize,
    this.menuItemPadding,
  });

  final LayerLink link;
  final double width;
  final List<String> options;
  final String value;
  final String Function(String) display;
  final ValueChanged<String> onSelect;
  final double? menuRadius;
  final double? menuItemFontSize;
  final EdgeInsetsGeometry? menuItemPadding;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => '关闭下拉菜单';

  @override
  Duration get transitionDuration => const Duration(milliseconds: 150);

  @override
  Widget buildPage(context, animation, secondaryAnimation) {
    // Align 提供 loose 约束：route 默认全屏 tight 约束会把面板拉成全屏。
    return Align(
      alignment: Alignment.topLeft,
      child: CompositedTransformFollower(
        link: link,
        targetAnchor: Alignment.bottomLeft,
        followerAnchor: Alignment.topLeft,
        offset: const Offset(0, 4),
        child: _AnimatedDropdownMenuPanel(
          width: width,
          options: options,
          value: value,
          display: display,
          onSelect: onSelect,
          menuRadius: menuRadius,
          menuItemFontSize: menuItemFontSize,
          menuItemPadding: menuItemPadding,
        ),
      ),
    );
  }

  @override
  Widget buildTransitions(context, animation, secondaryAnimation, child) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    );
  }
}

class _AnimatedDropdownMenuPanel extends StatefulWidget {
  const _AnimatedDropdownMenuPanel({
    required this.width,
    required this.options,
    required this.value,
    required this.display,
    required this.onSelect,
    this.menuRadius,
    this.menuItemFontSize,
    this.menuItemPadding,
  });

  final double width;
  final List<String> options;
  final String value;
  final String Function(String) display;
  final ValueChanged<String> onSelect;

  /// 展开菜单圆角；为 null 时沿用默认 10，保持其他页面不变。
  final double? menuRadius;
  /// 菜单项文字字号；为 null 时沿用默认 14，保持其他页面不变。
  final double? menuItemFontSize;
  /// 菜单项内边距；为 null 时沿用默认横向 14、纵向 12，保持其他页面不变。
  final EdgeInsetsGeometry? menuItemPadding;

  @override
  State<_AnimatedDropdownMenuPanel> createState() => _AnimatedDropdownMenuPanelState();
}

class _AnimatedDropdownMenuPanelState extends State<_AnimatedDropdownMenuPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    reverseDuration: const Duration(milliseconds: 150),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final menuWidth = widget.width.clamp(140.0, screenWidth - 24);
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1.0).animate(_fade),
        alignment: Alignment.topCenter,
        child: Material(
          color: const Color(0xFFF9F1EA),
          elevation: 0,
          borderRadius: BorderRadius.circular(widget.menuRadius ?? 10),
          child: Container(
            width: menuWidth,
            decoration: BoxDecoration(
              border: Border.all(color: cardBorder),
              borderRadius: BorderRadius.circular(widget.menuRadius ?? 10),
            ),
            child: ConstrainedBox(
              // 最多露出约 6 项（单项约 42），超出后滚动，避免菜单过高无法选择。
              constraints: BoxConstraints(maxHeight: 6 * 42),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                for (final (i, option) in widget.options.indexed) ...[
                  if (i > 0)
                    Container(height: 1, color: cardBorder),
                  InkWell(
                    onTap: () => widget.onSelect(option),
                    child: Container(
                      color: option == widget.value
                          ? primary
                          : Colors.transparent,
                      padding: widget.menuItemPadding ??
                          const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                      child: Text(
                        widget.display(option),
                        style: TextStyle(
                          fontSize: widget.menuItemFontSize ?? 14,
                          fontWeight: option == widget.value
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color:
                              option == widget.value ? Colors.white : ink,
                        ),
                      ),
                    ),
                  ),
                ],
                ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
