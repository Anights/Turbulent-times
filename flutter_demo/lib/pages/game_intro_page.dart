import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class GameIntroPage extends StatefulWidget {
  const GameIntroPage({super.key});

  @override
  State<GameIntroPage> createState() => _GameIntroPageState();
}

class _GameIntroPageState extends State<GameIntroPage> {
  static const double _tocFontSize = 13;

  final GlobalKey _contentListKey = GlobalKey();
  final ScrollController _contentController = ScrollController();
  final List<GlobalKey> _sectionKeys = [];
  final List<GlobalKey> _headingKeys = [];
  final Map<int, double> _sectionHeights = {};
  int _selected = 0;
  int _jumpToken = 0;
  bool _jumping = false;
  bool _checkScheduled = false;

  @override
  void initState() {
    super.initState();
    _contentController.addListener(_onContentScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleActiveCheck();
    });
  }

  @override
  void dispose() {
    _contentController.removeListener(_onContentScroll);
    _contentController.dispose();
    super.dispose();
  }

  double _averageSectionHeight() {
    if (_sectionHeights.isEmpty) return 220;
    final total = _sectionHeights.values.fold<double>(0, (a, b) => a + b);
    return total / _sectionHeights.length;
  }

  (int index, double contentOffset)? _currentHeadingBoundary() {
    final listBox =
        _contentListKey.currentContext?.findRenderObject() as RenderBox?;
    if (listBox == null) return null;
    final viewportTop = listBox.localToGlobal(Offset.zero).dy;
    int? passedIndex;
    double? passedTop;
    int? belowIndex;
    double? belowTop;
    for (var i = 0; i < _headingKeys.length; i++) {
      final ctx = _headingKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject();
      if (box is! RenderBox) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= viewportTop + 0.5) {
        if (passedIndex == null || i > passedIndex) {
          passedIndex = i;
          passedTop = top;
        }
      } else if (belowTop == null || top < belowTop) {
        belowIndex = i;
        belowTop = top;
      }
    }
    final index = passedIndex ?? belowIndex;
    final top = passedIndex != null ? passedTop : belowTop;
    if (index == null || top == null) return null;
    return (index, _contentController.offset + (top - viewportTop));
  }

  void _measureSectionHeights() {
    for (var i = 0; i < _sectionKeys.length; i++) {
      final ctx = _sectionKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject();
      if (box is RenderBox) _sectionHeights[i] = box.size.height;
    }
  }

  int? _findActiveIndex() {
    _measureSectionHeights();
    final boundary = _currentHeadingBoundary();
    return boundary?.$1;
  }

  void _scheduleActiveCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted) return;
      final active = _findActiveIndex();
      if (_jumping || active == null || active == _selected) return;
      setState(() => _selected = active);
    });
  }

  void _onContentScroll() {
    _scheduleActiveCheck();
  }

  Future<void> _jumpTo(int index) async {
    if (index < 0 || index >= _headingKeys.length) return;
    final token = ++_jumpToken;
    setState(() {
      _selected = index;
      _jumping = true;
    });
    await _scrollToSection(index, token);
    if (!mounted || token != _jumpToken) return;
    setState(() => _jumping = false);
  }

  Future<void> _ensureVisible(
    GlobalKey key, {
    Duration duration = const Duration(milliseconds: 200),
  }) async {
    final targetContext = key.currentContext;
    if (targetContext == null) return;
    await Scrollable.ensureVisible(
      targetContext,
      alignment: 0.0,
      duration: duration,
      curve: Curves.easeOut,
    );
  }

  Future<void> _scrollToSection(int index, int token) async {
    final targetKey = _headingKeys[index];
    if (targetKey.currentContext != null) {
      await _ensureVisible(
        targetKey,
        duration: const Duration(milliseconds: 250),
      );
      return;
    }
    for (var attempt = 0; attempt < 6; attempt++) {
      if (!mounted || token != _jumpToken || !_contentController.hasClients) {
        return;
      }
      _measureSectionHeights();
      final boundary = _currentHeadingBoundary();
      if (boundary == null) return;
      if (targetKey.currentContext != null) {
        await _ensureVisible(targetKey);
        return;
      }
      final estimatedOffset =
          (boundary.$2 + (index - boundary.$1) * _averageSectionHeight())
              .clamp(
                _contentController.position.minScrollExtent,
                _contentController.position.maxScrollExtent,
              )
              .toDouble();
      await _contentController.animateTo(
        estimatedOffset,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
      if (!mounted || token != _jumpToken) return;
      await WidgetsBinding.instance.endOfFrame;
    }
    await _ensureVisible(targetKey);
  }

  @override
  Widget build(BuildContext context) {
    final intro = AppDataScope.of(context).intro;
    final sections = intro.sections;
    if (_sectionKeys.length != sections.length) {
      _sectionKeys
        ..clear()
        ..addAll(List.generate(sections.length, (_) => GlobalKey()));
      _headingKeys
        ..clear()
        ..addAll(List.generate(sections.length, (_) => GlobalKey()));
      _sectionHeights.clear();
      if (_selected >= sections.length) _selected = 0;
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
            Expanded(
              child: sections.isEmpty
                  ? const Center(
                      child: Text(
                        'intro.json 尚无内容',
                        style: TextStyle(fontSize: 14, color: sub),
                      ),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildToc(sections),
                        Expanded(child: _buildContent(sections)),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToc(List<IntroSection> sections) {
    return SizedBox(
      width: 80,
      child: ListView.builder(
        padding: const EdgeInsets.only(left: 12, right: 4, bottom: 24),
        itemCount: sections.length,
        itemBuilder: (context, index) {
          final section = sections[index];
          final selected = index == _selected;
          return InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _jumpTo(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 3,
                    height: _tocFontSize,
                    color: selected ? primary : Colors.transparent,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      section.title,
                      style: TextStyle(
                        fontSize: _tocFontSize,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected ? primary : sub,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(List<IntroSection> sections) {
    return ListView.builder(
      key: _contentListKey,
      controller: _contentController,
      padding: const EdgeInsets.only(left: 8, right: 16, bottom: 24),
      itemCount: sections.length,
      itemBuilder: (context, index) => _buildSection(index, sections[index]),
    );
  }

  Widget _buildSection(int index, IntroSection section) {
    return Padding(
      key: _sectionKeys[index],
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            key: _headingKeys[index],
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(width: 3, height: 16, color: primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  section.heading,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ListCard(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (p, paragraph) in section.paragraphs.indexed) ...[
                    if (p > 0) const SizedBox(height: 10),
                    Text(
                      paragraph,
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
        ],
      ),
    );
  }
}
