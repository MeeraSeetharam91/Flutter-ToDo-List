import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_list/core/constants/storage_keys.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';
import 'package:todo_list/features/todo/domain/todo_repository.dart';

class SharedPrefsTodoRepository implements TodoRepository {
  final SharedPreferences _prefs;

  SharedPrefsTodoRepository(this._prefs);

  @override
  Future<List<TodoItem>> getAll() async {
    final jsonString = _prefs.getString(StorageKeys.todos);
    if (jsonString == null || jsonString.isEmpty) return [];
    final List<dynamic> jsonList =
        json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> add(TodoItem item) async {
    final items = await getAll();
    items.add(item);
    await _persist(items);
  }

  @override
  Future<void> update(TodoItem item) async {
    final items = await getAll();
    final index = items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      items[index] = item;
      await _persist(items);
    }
  }

  @override
  Future<void> delete(String id) async {
    final items = await getAll();
    items.removeWhere((e) => e.id == id);
    await _persist(items);
  }

  @override
  Future<void> saveAll(List<TodoItem> items) => _persist(items);

  Future<void> _persist(List<TodoItem> items) async {
    final jsonString = json.encode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.todos, jsonString);
  }
}
