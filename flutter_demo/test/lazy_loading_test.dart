import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:manual_turbid/data/app_data.dart';
import 'package:manual_turbid/data/favorites.dart';
import 'package:manual_turbid/data/titles_store.dart';
import 'package:manual_turbid/pages/compendium_page.dart';
import 'package:manual_turbid/ui/theme.dart';

void main() {
  testWidgets('图鉴列表懒加载：离屏条目不渲染，滚动后出现', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1080, 800);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final data = await AppData.load();
    final favorites = await FavoritesStore.load();
    final titles = await TitlesStore.load();

    Widget wrap(String category) => MaterialApp(
          theme: buildAppTheme(),
          home: AppDataScope(
            data: data,
            child: FavoritesScope(
              store: favorites,
              child: TitlesScope(
                store: titles,
                child: CompendiumPage(
                  key: ValueKey(category),
                  initialCategory: category,
                ),
              ),
            ),
          ),
        );

    // 用大量合成条目验证：内功列表 200 条，初始视口只应渲染少量卡片
    final many = AppData(
      meta: data.meta,
      intro: data.intro,
      guides: data.guides,
      characters: data.characters,
      skills: data.skills,
      achievements: data.achievements,
      entries: data.entries,
      changelogs: data.changelogs,
      avoidGuide: data.avoidGuide,
      formulas: data.formulas,
      titles: data.titles,
      neigong: [
        for (var i = 0; i < 200; i++)
          NeigongEntry(
            id: 'ng-off-$i',
            name: '离屏条目$i',
            grade: '中阶',
            rows: [
              ('内功效果', '效果文案$i'),
              ('获取', '测试获取$i'),
            ],
          ),
      ],
      equipment: data.equipment,
      crafts: data.crafts,
      talents: data.talents,
      dungeonDrops: data.dungeonDrops,
      resourceTypes: data.resourceTypes,
      mapEntries: data.mapEntries,
      dataErrors: data.dataErrors,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: AppDataScope(
          data: many,
          child: FavoritesScope(
            store: favorites,
            child: TitlesScope(
              store: titles,
              child: const CompendiumPage(
                key: ValueKey('内功'),
                initialCategory: '内功',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('200 / 200 条'), findsOneWidget);
    expect(find.text('离屏条目0'), findsOneWidget);
    // 懒加载：视口高度 800 只能容纳约 10 张卡片，远处条目不应渲染
    expect(find.text('离屏条目199'), findsNothing);
    expect(find.text('离屏条目150'), findsNothing);
    // 已渲染的卡片数量应远小于总数 200
    final viewportCards = find
        .byWidgetPredicate(
            (w) => w is Text && (w.data ?? '').startsWith('离屏条目'))
        .evaluate()
        .length;
    expect(viewportCards, lessThan(30));

    // 滚动到底部后末尾条目出现
    await tester.scrollUntilVisible(
      find.text('离屏条目199'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('离屏条目199'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // 展开 1~4 行数据集：逐条展开收起无异常
    await tester.pumpWidget(wrap('内功'));
    await tester.pumpAndSettle();
    expect(find.text('测试内功·一行'), findsOneWidget);
    await tester.tap(find.text('测试内功·四行'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('初始内功，新手赠送'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(wrap('技艺'));
    await tester.pumpAndSettle();
    expect(find.text('测试技艺·四行'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
