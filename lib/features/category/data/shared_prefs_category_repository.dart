import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_list/core/constants/storage_keys.dart';
import 'package:todo_list/features/category/domain/category_repository.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';

class SharedPrefsCategoryRepository implements CategoryRepository {
  final SharedPreferences _prefs;

  SharedPrefsCategoryRepository(this._prefs);

  @override
  Future<List<TodoCategory>> getAll() async {
    final jsonString = _prefs.getString(StorageKeys.categories);
    if (jsonString == null || jsonString.isEmpty) return [];
    final List<dynamic> jsonList =
        json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((e) => TodoCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> add(TodoCategory category) async {
    final categories = await getAll();
    categories.add(category);
    await _persist(categories);
  }

  @override
  Future<void> delete(String id) async {
    final categories = await getAll();
    categories.removeWhere((e) => e.id == id);
    await _persist(categories);
  }

  @override
  Future<void> saveAll(List<TodoCategory> categories) => _persist(categories);

  Future<void> _persist(List<TodoCategory> categories) async {
    final jsonString =
        json.encode(categories.map((e) => e.toJson()).toList());
    await _prefs.setString(StorageKeys.categories, jsonString);
  }
}
