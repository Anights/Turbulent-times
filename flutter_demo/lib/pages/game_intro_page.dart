import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class GameIntroPage extends StatefulWidget {
  const GameIntroPage({super.key});

  @override
  State<GameIntroPage> createState() => _GameIntroPageState();
}

class _GameIntroPageState extends State<GameIntroPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final GlobalKey _menuButtonKey = GlobalKey();
  final GlobalKey _barDividerKey = GlobalKey();
  OverlayEntry? _menuOverlay;
  String _query = '';
  int? _filterIndex;
  bool _menuClosing = false;

  late final AnimationController _menuController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  late final Animation<Offset> _menuSlide = Tween(
    begin: const Offset(-1, 0),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _menuController, curve: Curves.easeOut));

  @override
  void dispose() {
    _removeMenuOverlay(immediate: true);
    _menuController.dispose();
    _controller.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool _matches(String text, String query) => text.contains(query);

  void _toggleMenu() {
    if (_menuOverlay != null) {
      _closeMenu();
      return;
    }
    if (_menuClosing) return;
    final sections = AppDataScope.of(context).intro.sections;
    if (sections.isEmpty) return;
    final box = _barDividerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final top = box.localToGlobal(Offset.zero).dy + box.size.height;

    _menuOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _closeMenu,
            ),
          ),
          Positioned(
            left: 0,
            top: top,
            bottom: 0,
            width: MediaQuery.of(context).size.width * 0.4,
            child: SlideTransition(
              position: _menuSlide,
              child: Material(
                elevation: 8,
                color: Colors.white,
                shape: const Border(
                  right: BorderSide(color: cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 14, 20, 6),
                      child: Text(
                        '导航',
                        style: TextStyle(fontSize: 12, color: sub),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                        itemCount: sections.length + 1,
                        itemBuilder: (context, index) {
                          final isAll = index == 0;
                          final sectionIndex = index - 1;
                          final selected = isAll
                              ? _filterIndex == null
                              : _filterIndex == sectionIndex;
                          final label =
                              isAll ? '全部章节' : sections[sectionIndex].title;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                _closeMenu();
                                setState(() {
                                  _filterIndex = isAll ? null : sectionIndex;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? const Color(0xFFF8E7ED)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected ? primary : ink,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_menuOverlay!);
    _menuController.forward(from: 0);
    setState(() {});
  }

  void _closeMenu() {
    if (_menuClosing) return;
    final entry = _menuOverlay;
    if (entry == null) return;
    _menuOverlay = null;
    _menuClosing = true;
    _menuController.reverse().whenComplete(() {
      entry.remove();
      _menuClosing = false;
    });
  }

  void _removeMenuOverlay({bool immediate = false}) {
    final entry = _menuOverlay;
    _menuOverlay = null;
    if (entry == null) return;
    if (immediate) {
      _menuController.stop();
      entry.remove();
    } else {
      _closeMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    final intro = AppDataScope.of(context).intro;
    final sections = intro.sections;
    final query = _query.trim();

    final List<(IntroSection, List<String>)> results;
    if (query.isNotEmpty) {
      results = [
        for (final section in sections)
          (
            section,
            section.paragraphs.where((p) => _matches(p, query)).toList(),
          ),
      ].where((r) => r.$2.isNotEmpty).toList();
    } else if (_filterIndex != null && _filterIndex! < sections.length) {
      final section = sections[_filterIndex!];
      results = [(section, section.paragraphs)];
    } else {
      results = [
        for (final section in sections) (section, section.paragraphs),
      ];
    }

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
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF8E7ED),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.info_outline,
                                  color: primary,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (intro.author.isNotEmpty) ...[
                                      Text(
                                        intro.author,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: primary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                    ],
                                    Text(
                                      intro.title,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      intro.subtitle,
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
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: _SearchBarHeaderDelegate(
                      height: 48,
                      child: Container(
                        color: pageBg,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                OutlinedButton(
                                  key: _menuButtonKey,
                                  onPressed: _toggleMenu,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: ink,
                                    side: const BorderSide(color: cardBorder),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(36, 36),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Icon(Icons.menu, size: 20),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    height: 36,
                                    alignment: Alignment.centerLeft,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(color: cardBorder),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 4),
                                    child: TextField(
                                      controller: _controller,
                                      focusNode: _searchFocusNode,
                                      onTapOutside: (_) =>
                                          _searchFocusNode.unfocus(),
                                      onChanged: (value) =>
                                          setState(() => _query = value),
                                      textAlignVertical:
                                          TextAlignVertical.center,
                                      decoration: InputDecoration(
                                        hintText: '搜索章节或内容',
                                        suffixIcon: query.isEmpty
                                            ? null
                                            : IconButton(
                                                constraints:
                                                    const BoxConstraints(
                                                  minWidth: 32,
                                                  minHeight: 32,
                                                ),
                                                padding: EdgeInsets.zero,
                                                icon: const Icon(Icons.close,
                                                    color: sub, size: 18),
                                                onPressed: () {
                                                  _controller.clear();
                                                  setState(() => _query = '');
                                                },
                                              ),
                                        isCollapsed: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 8),
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () => _searchFocusNode.unfocus(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    '搜索',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            Container(
                              key: _barDividerKey,
                              height: 1,
                              color: cardBorder,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (results.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          sections.isEmpty
                              ? 'intro.json 尚无内容'
                              : '没有匹配「$query」的内容',
                          style: const TextStyle(fontSize: 14, color: sub),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      sliver: SliverList.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == results.length - 1 ? 0 : 12,
                            ),
                            child: _sectionCard(
                              results[index].$1,
                              results[index].$2,
                            ),
                          );
                        },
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

  Widget _sectionCard(IntroSection section, List<String> paragraphs) {
    return ListCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              section.heading,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 10),
            for (final (i, line) in paragraphs.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              Text(
                line,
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
    );
  }
}

class _SearchBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _SearchBarHeaderDelegate({
    required this.height,
    required this.child,
  });

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) =>
      child;

  @override
  bool shouldRebuild(covariant _SearchBarHeaderDelegate oldDelegate) =>
      height != oldDelegate.height || child != oldDelegate.child;
}
