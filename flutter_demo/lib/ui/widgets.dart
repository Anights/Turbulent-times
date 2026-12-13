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

  @override
  State<AnimatedDropdown> createState() => AnimatedDropdownState();
}

class AnimatedDropdownState extends State<AnimatedDropdown> {
  final LayerLink _link = LayerLink();
  final GlobalKey _buttonKey = GlobalKey();
  OverlayEntry? _entry;
  bool _open = false;
  double _buttonWidth = 0;

  void _toggle() {
    if (_open) {
      _close();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    final box =
        _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    _buttonWidth = box.size.width;
    final overlay = Overlay.of(context);
    _entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _close,
            child: const SizedBox.expand(),
          ),
          CompositedTransformFollower(
            link: _link,
            targetAnchor: Alignment.bottomLeft,
            followerAnchor: Alignment.topLeft,
            offset: const Offset(0, 4),
            child: _AnimatedDropdownMenuPanel(
              width: _buttonWidth,
              options: widget.options,
              value: widget.value,
              display: widget.display,
              onSelect: (v) {
                _close();
                widget.onChanged(v);
              },
              menuRadius: widget.menuRadius,
              menuItemFontSize: widget.menuItemFontSize,
              menuItemPadding: widget.menuItemPadding,
            ),
          ),
        ],
      ),
    );
    overlay.insert(_entry!);
    setState(() => _open = true);
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() => _open = false);
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
          elevation: 4,
          shadowColor: Colors.black26,
          borderRadius: BorderRadius.circular(widget.menuRadius ?? 10),
          child: Container(
            width: menuWidth,
            decoration: BoxDecoration(
              border: Border.all(color: cardBorder),
              borderRadius: BorderRadius.circular(widget.menuRadius ?? 10),
            ),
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
    );
  }
}
