import 'package:todo_list/features/category/domain/todo_category.dart';

abstract class CategoryRepository {
  Future<List<TodoCategory>> getAll();
  Future<void> add(TodoCategory category);
  Future<void> delete(String id);
  Future<void> saveAll(List<TodoCategory> categories);
}
