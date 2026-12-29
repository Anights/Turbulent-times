import 'package:flutter/material.dart';
import 'dart:async';

import 'data/app_data.dart';
import 'data/favorites.dart';
import 'data/titles_store.dart';
// 数据热更新暂时禁用（见 ToDone.md），恢复时取消此导入与 initState 中的静默检查
// import 'data/update_service.dart';
import 'data/collection_store.dart';
import 'pages/compendium_page.dart';

import 'pages/data_error_page.dart';
import 'pages/guide_directory_page.dart';
import 'pages/home_page.dart';
import 'pages/map_page.dart';
import 'ui/theme.dart';
import 'update/update_dialog.dart';

void main() {
  runApp(const BootstrapApp());
}

class BootstrapApp extends StatelessWidget {
  const BootstrapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '浊世江湖·手册',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const RootLoader(),
    );
  }
}

class RootLoader extends StatefulWidget {
  const RootLoader({super.key});

  @override
  State<RootLoader> createState() => _RootLoaderState();
}

class _RootLoaderState extends State<RootLoader> {
  late final Future<(AppData, FavoritesStore, TitlesStore, CollectionStore)>
      _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
    // 数据热更新静默检查暂时禁用（入口已隐藏，见 ToDone.md）；恢复时取消下行注释
    // unawaited(Future<void>.delayed(const Duration(seconds: 3))
    //     .then((_) => DataUpdateService.silentInit()));
  }

  Future<(AppData, FavoritesStore, TitlesStore, CollectionStore)>
      _load() async {
    final data = await AppData.load();
    final favorites = await FavoritesStore.load();
    final titles = await TitlesStore.load();
    final collection = await CollectionStore.load();
    return (data, favorites, titles, collection);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<
        (AppData, FavoritesStore, TitlesStore, CollectionStore)>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return DataErrorPage(
            errors: ['应用初始化失败：${snapshot.error}'],
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final (data, favorites, titles, collection) = snapshot.data!;
        return MaterialApp(
          title: '浊世江湖·手册',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          builder: (context, child) => AppDataScope(
            data: data,
            child: FavoritesScope(
              store: favorites,
              child: TitlesScope(
                store: titles,
                child: CollectionScope(
                  store: collection,
                  child: child!,
                ),
              ),
            ),
          ),
          home: const RootShell(),
        );
      },
    );
  }
}

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;
  String _compendiumCategory = '角色';
  String? _compendiumExpandedId;

  @override
  void initState() {
    super.initState();
    // 冷启动延迟数秒后静默检查 App 更新；仅 initState 执行一次，
    // 从后台切回（热启动）不会重新触发
    Future<void>.delayed(const Duration(seconds: 5)).then((_) {
      if (!mounted) return;
      checkAndShowUpdate(context);
    });
  }

  void _openCompendium(String category, {String? expandId}) {
    setState(() {
      _index = 1;
      _compendiumCategory = category;
      _compendiumExpandedId = expandId;
    });
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: '主页',
    ),
    // NavigationDestination(
    //   icon: Icon(Icons.calculate_outlined),
    //   selectedIcon: Icon(Icons.calculate),
    //   label: '计算',
    // ),
    // NavigationDestination(
    //   icon: Icon(Icons.group_outlined),
    //   selectedIcon: Icon(Icons.group),
    //   label: '配队',
    // ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: '图鉴',
    ),
    NavigationDestination(
      icon: Icon(Icons.map_outlined),
      selectedIcon: Icon(Icons.map),
      label: '地图',
    ),
    NavigationDestination(
      icon: Icon(Icons.article_outlined),
      selectedIcon: Icon(Icons.article),
      label: '攻略',
    ),
  ];

  void _selectTab(int i) {
    FocusScope.of(context).unfocus();
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomePage(onOpenCompendium: _openCompendium),
          // const StubPage(label: '计算'),
          // const StubPage(label: '配队'),
          CompendiumPage(
            key: ValueKey('$_compendiumCategory:$_compendiumExpandedId'),
            initialCategory: _compendiumCategory,
            initialExpandedId: _compendiumExpandedId,
          ),
          const MapPage(),
          const GuideDirectoryPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _selectTab,
        destinations: _destinations,
      ),
    );
  }
}
