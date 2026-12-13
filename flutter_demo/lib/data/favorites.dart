import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStore extends ChangeNotifier {
  FavoritesStore._(Set<String> ids) : _ids = ids;

  static const _key = 'favorites.v1';

  final Set<String> _ids;

  static Future<FavoritesStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? const <String>[];
    return FavoritesStore._(list.toSet());
  }

  List<String> get ids => _ids.toList();

  bool contains(String id) => _ids.contains(id);

  bool isCollected(String id) => contains(id);

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _ids.toList());
  }
}

class FavoritesScope extends InheritedNotifier<FavoritesStore> {
  const FavoritesScope({
    super.key,
    required FavoritesStore store,
    required super.child,
  }) : super(notifier: store);

  static FavoritesStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FavoritesScope>()!.notifier!;
}
