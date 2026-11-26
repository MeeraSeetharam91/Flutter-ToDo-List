import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_list/core/constants/default_categories.dart';
import 'package:todo_list/core/providers/shared_preferences_provider.dart';
import 'package:todo_list/features/category/data/shared_prefs_category_repository.dart';
import 'package:todo_list/features/category/domain/category_repository.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return SharedPrefsCategoryRepository(prefs);
});

final categoryListProvider =
    AsyncNotifierProvider<CategoryListNotifier, List<TodoCategory>>(
  CategoryListNotifier.new,
);

final selectedCategoryFilterProvider =
    NotifierProvider<SelectedCategoryNotifier, String?>(
  SelectedCategoryNotifier.new,
);

class SelectedCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? categoryId) => state = categoryId;
}

class CategoryListNotifier extends AsyncNotifier<List<TodoCategory>> {
  late final CategoryRepository _repository;

  @override
  Future<List<TodoCategory>> build() async {
    _repository = ref.read(categoryRepositoryProvider);
    final categories = await _repository.getAll();
    if (categories.isEmpty) {
      final defaults = DefaultCategories.seed;
      await _repository.saveAll(defaults);
      return defaults;
    }
    return categories;
  }

  Future<void> addCategory(TodoCategory category) async {
    final current = state.value ?? [];
    final updated = [...current, category];
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> deleteCategory(String id) async {
    final current = state.value ?? [];
    final updated = current.where((c) => c.id != id).toList();
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }
}
