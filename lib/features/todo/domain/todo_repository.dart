import 'package:todo_list/features/todo/domain/todo_item.dart';

abstract class TodoRepository {
  Future<List<TodoItem>> getAll();
  Future<void> add(TodoItem item);
  Future<void> update(TodoItem item);
  Future<void> delete(String id);
  Future<void> saveAll(List<TodoItem> items);
}
