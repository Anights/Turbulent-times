import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CollectionStore extends ChangeNotifier {
  CollectionStore._(Set<String> ids) : _collected = ids;

  static const _key = 'collection.collected.v1';

  final Set<String> _collected;

  static Future<CollectionStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? const <String>[];
    return CollectionStore._(list.toSet());
  }

  bool isCollected(String id) => _collected.contains(id);

  void toggle(String id) {
    if (!_collected.remove(id)) _collected.add(id);
    _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _collected.toList());
  }
}

class CollectionScope extends InheritedNotifier<CollectionStore> {
  const CollectionScope({
    super.key,
    required CollectionStore store,
    required super.child,
  }) : super(notifier: store);

  static CollectionStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CollectionScope>()!.notifier!;
}
