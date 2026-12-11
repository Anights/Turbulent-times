import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_demo/data/app_data.dart';
import 'package:flutter_demo/data/favorites.dart';
import 'package:flutter_demo/data/titles_store.dart';
import 'package:flutter_demo/pages/compendium_page.dart';
import 'package:flutter_demo/ui/theme.dart';

void main() {
  testWidgets('内功与技艺 1~4 行展开条目逐条验证', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1080, 2400);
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

    Future<void> checkCategory(String category,
        List<(String, List<String>)> cases) async {
      await tester.pumpWidget(wrap(category));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$category 初始渲染异常');
      for (final (name, values) in cases) {
        // 条目文案须可见（计数文案 4 / 4 条也一并核对）
        expect(find.text(name), findsWidgets,
            reason: '$category 缺少条目 $name');
        await tester.ensureVisible(find.text(name).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(name).first);
        // 等展开动画走完，期间不能有溢出/异常
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull,
              reason: '$category 展开 $name 时异常');
        }
        await tester.pumpAndSettle();
        for (final v in values) {
          expect(find.text(v), findsWidgets,
              reason: '$category/$name 展开后缺少条目行: $v');
        }
        expect(find.text('4 / 4 条'), findsOneWidget);
        // 收起
        await tester.tap(find.text(name).first);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          expect(tester.takeException(), isNull,
              reason: '$category 收起 $name 时异常');
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }

    await checkCategory('内功', [
      ('测试内功·一行', ['仅一条展开行：生命上限提高 15%。']),
      ('测试内功·两行', ['内息上限提高 20%。', '门派进阶任务链']),
      ('测试内功·三行', [
        '水中战斗时攻击提高 12%。',
        '每日吐纳三周天，持续十日。',
        '东海钓叟好感度 6 级'
      ]),
      ('测试内功·四行', [
        '脱离战斗后生命恢复速度提高 50%。',
        '晨昏定点行功，不得间断。',
        '对寒毒类负面状态抗性提高 30%。',
        '初始内功，新手赠送'
      ]),
    ]);

    await checkCategory('技艺', [
      ('测试技艺·一行', ['仅一条展开行：制作回复与增益类菜品。']),
      ('测试技艺·两行', ['炼制丹药，二阶丹方需要等级三级以上。', '药王谷入门考核']),
      ('测试技艺·三行', ['打造与重铸武器装备，可附加词条。', '锻造等级五级开放精炼功能。', '龙泉铁匠铺学徒登记']),
      ('测试技艺·四行', [
        '抄录武学残卷，可补全残缺秘籍。',
        '书法等级四级开放批注残卷。',
        '抄录稀有秘籍可换取书院藏书阁入场券。',
        '金陵书院求学'
      ]),
    ]);
  });
}
