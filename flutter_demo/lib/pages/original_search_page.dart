import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

bool _matches(SearchEntry entry, String query) {
  if (query.isEmpty) return true;
  return entry.title.contains(query) ||
      entry.tag.contains(query) ||
      entry.body.any((line) => line.contains(query));
}

class OriginalSearchPage extends StatefulWidget {
  const OriginalSearchPage({super.key, this.initialQuery});

  /// 收藏页点击“任务”类条目时，预填该任务的主标题，并让其排在检索首位。
  final String? initialQuery;

  @override
  State<OriginalSearchPage> createState() => _OriginalSearchPageState();
}

class _OriginalSearchPageState extends State<OriginalSearchPage> {
  String _query = '';
  late final TextEditingController _controller;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery ?? '';
    _controller = TextEditingController(text: _query);
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = AppDataScope.of(context).entries;
    final query = _query.trim();
    final results = entries.where((e) => _matches(e, query)).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // 固定头部：不随列表滚动。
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
                                  color: const Color(0xFFF7E3DC),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.search,
                                  color: Color(0xFFA03A2E),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '原版攻略检索',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      entries.isEmpty
                                          ? '数据文件未加载'
                                          : '原版攻略任务、NPC、地点和关键词。',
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
                      height: 84,
                      child: Container(
                        color: pageBg,
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                              child: TextField(
                                controller: _controller,
                                focusNode: _searchFocusNode,
                                onTapOutside: (_) => _searchFocusNode.unfocus(),
                                onChanged: (value) => setState(() => _query = value),
                                decoration: InputDecoration(
                                  hintText: '搜索原版攻略任务、NPC 或地点',
                                  prefixIcon: const Icon(Icons.search, color: sub),
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding:
                                      const EdgeInsets.symmetric(vertical: 0),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(color: cardBorder),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                    borderSide: const BorderSide(color: primary),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                              child: Row(
                                children: [
                                  const Text(
                                    '输入关键字检索',
                                    style: TextStyle(fontSize: 13, color: sub),
                                  ),
                                  const Spacer(),
                                  Text(
                                    '${results.length} 条',
                                    style: const TextStyle(fontSize: 13, color: sub),
                                  ),
                                ],
                              ),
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
                          query.isEmpty
                              ? 'entries.json 尚无数据'
                              : '没有匹配「$query」的条目',
                          style: const TextStyle(fontSize: 14, color: sub),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index == results.length - 1 ? 0 : 12,
                            ),
                            child: _entryCard(results[index]),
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

  Widget _entryCard(SearchEntry entry) {
    return ListCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    entry.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
                FavoriteButton(id: 'entry:${entry.id}', compact: true),
              ],
            ),
            if (entry.tag.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(entry.tag, style: const TextStyle(fontSize: 12, color: sub)),
            ],
            const SizedBox(height: 10),
            for (final (i, line) in entry.body.indexed) ...[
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
