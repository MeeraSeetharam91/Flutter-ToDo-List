import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_list/core/providers/shared_preferences_provider.dart';
import 'package:todo_list/features/category/domain/category_providers.dart';
import 'package:todo_list/features/todo/data/shared_prefs_todo_repository.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';
import 'package:todo_list/features/todo/domain/todo_repository.dart';

final todoRepositoryProvider = Provider<TodoRepository>((ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return SharedPrefsTodoRepository(prefs);
});

final todoListProvider =
    AsyncNotifierProvider<TodoListNotifier, List<TodoItem>>(
  TodoListNotifier.new,
);

final filteredTodoListProvider = Provider<AsyncValue<List<TodoItem>>>((ref) {
  final todosAsync = ref.watch(todoListProvider);
  final selectedCategory = ref.watch(selectedCategoryFilterProvider);

  return todosAsync.whenData((todos) {
    if (selectedCategory == null) return todos;
    return todos.where((t) => t.categoryId == selectedCategory).toList();
  });
});

class TodoListNotifier extends AsyncNotifier<List<TodoItem>> {
  late final TodoRepository _repository;

  @override
  Future<List<TodoItem>> build() async {
    _repository = ref.read(todoRepositoryProvider);
    return _repository.getAll();
  }

  Future<void> addTodo(TodoItem item) async {
    final current = state.value ?? [];
    final updated = [...current, item];
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> updateTodo(TodoItem item) async {
    final current = state.value ?? [];
    final updated = current.map((e) => e.id == item.id ? item : e).toList();
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> toggleComplete(String id) async {
    final current = state.value ?? [];
    final updated = current.map((e) {
      if (e.id != id) return e;
      final completed = !e.isCompleted;
      return e.copyWith(
        isCompleted: completed,
        progress: completed ? 1.0 : e.progress,
      );
    }).toList();
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> deleteTodo(String id) async {
    final current = state.value ?? [];
    final updated = current.where((e) => e.id != id).toList();
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> undoDelete(TodoItem item, int index) async {
    final current = state.value ?? [];
    final updated = [...current];
    if (index <= updated.length) {
      updated.insert(index, item);
    } else {
      updated.add(item);
    }
    await _repository.saveAll(updated);
    state = AsyncValue.data(updated);
  }
}
