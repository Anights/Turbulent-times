import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:manual_turbid/data/app_data.dart';
import 'package:manual_turbid/data/favorites.dart';
import 'package:manual_turbid/data/titles_store.dart';
import 'package:manual_turbid/pages/compendium_page.dart';
import 'package:manual_turbid/ui/theme.dart';

void main() {
  testWidgets('副本掉落图鉴：三级展开与搜索', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final data = await AppData.load();
    expect(data.dungeonDrops.length, 2);
    final totalDrops =
        data.dungeonDrops.fold(0, (s, d) => s + d.dropCount);
    expect(totalDrops, greaterThan(0));

    final favorites = await FavoritesStore.load();
    final titles = await TitlesStore.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: AppDataScope(
          data: data,
          child: FavoritesScope(
            store: favorites,
            child: TitlesScope(
              store: titles,
              child: const CompendiumPage(
                key: ValueKey('副本掉落'),
                initialCategory: '副本掉落',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('副本掉落图鉴'), findsOneWidget);
    expect(find.text('2 / 2 个副本'), findsOneWidget);
    expect(find.text('玄武岛'), findsOneWidget);
    expect(find.text('盗神 袁幽冥'), findsNothing, reason: '未展开副本时不应渲染 Boss');

    // 展开副本 -> Boss 列表可见
    await tester.ensureVisible(find.text('玄武岛').first);
    await tester.tap(find.text('玄武岛').first);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('2 个 Boss · 7 项掉落'), findsOneWidget);
    await tester.ensureVisible(find.text('盗神 袁幽冥').first);
    await tester.pumpAndSettle();
    expect(find.text('盗神 袁幽冥'), findsOneWidget);

    // 展开 Boss -> 掉落物品可见
    await tester.tap(find.text('盗神 袁幽冥').first);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    expect(find.text('A残月刀'), findsOneWidget);

    // 搜索 Boss 名应命中其所属副本
    await tester.enterText(
      find.widgetWithText(TextField, '名称、属性或获取方式'),
      '袁幽冥',
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 个副本'), findsOneWidget);
    expect(find.text('玄武岛'), findsOneWidget);
    expect(find.text('虎啸林'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
