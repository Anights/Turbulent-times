import 'package:flutter/material.dart';

import 'data/app_data.dart';
import 'data/favorites.dart';
import 'data/titles_store.dart';
import 'pages/compendium_page.dart';
import 'pages/data_error_page.dart';
import 'pages/guide_directory_page.dart';
import 'pages/home_page.dart';
import 'pages/stub_page.dart';
import 'ui/theme.dart';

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
  late final Future<(AppData, FavoritesStore, TitlesStore)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(AppData, FavoritesStore, TitlesStore)> _load() async {
    final data = await AppData.load();
    final favorites = await FavoritesStore.load();
    final titles = await TitlesStore.load();
    return (data, favorites, titles);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(AppData, FavoritesStore, TitlesStore)>(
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
        final (data, favorites, titles) = snapshot.data!;
        return MaterialApp(
          title: '浊世江湖·手册',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          builder: (context, child) => AppDataScope(
            data: data,
            child: FavoritesScope(
              store: favorites,
              child: TitlesScope(store: titles, child: child!),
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

  void _openCompendium(String category) {
    setState(() {
      _index = 3;
      _compendiumCategory = category;
    });
  }

  static const _destinations = [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: '主页',
    ),
    NavigationDestination(
      icon: Icon(Icons.calculate_outlined),
      selectedIcon: Icon(Icons.calculate),
      label: '计算',
    ),
    NavigationDestination(
      icon: Icon(Icons.group_outlined),
      selectedIcon: Icon(Icons.group),
      label: '配队',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: '图鉴',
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
          const StubPage(label: '计算'),
          const StubPage(label: '配队'),
          CompendiumPage(
            key: ValueKey(_compendiumCategory),
            initialCategory: _compendiumCategory,
          ),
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
