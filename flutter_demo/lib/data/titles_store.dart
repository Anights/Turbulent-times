import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TitlesStore extends ChangeNotifier {
  TitlesStore._(Set<String> ids) : _unlocked = ids;

  static const _key = 'titles.unlocked.v1';

  final Set<String> _unlocked;

  static Future<TitlesStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? const <String>[];
    return TitlesStore._(list.toSet());
  }

  List<String> get ids => _unlocked.toList();

  bool isUnlocked(String id) => _unlocked.contains(id);

  void toggle(String id) {
    if (!_unlocked.remove(id)) _unlocked.add(id);
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _unlocked.toList());
  }
}

class TitlesScope extends InheritedNotifier<TitlesStore> {
  const TitlesScope({
    super.key,
    required TitlesStore store,
    required super.child,
  }) : super(notifier: store);

  static TitlesStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TitlesScope>()!.notifier!;
}
