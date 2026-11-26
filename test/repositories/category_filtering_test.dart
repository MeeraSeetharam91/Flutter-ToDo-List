import 'package:flutter_test/flutter_test.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';

void main() {
  final now = DateTime(2026, 1, 15);

  final items = [
    TodoItem(id: '1', categoryId: 'cat_work', title: 'Task A', createdAt: now),
    TodoItem(id: '2', categoryId: 'cat_home', title: 'Task B', createdAt: now),
    TodoItem(id: '3', categoryId: 'cat_work', title: 'Task C', createdAt: now),
    TodoItem(
      id: '4',
      categoryId: 'cat_finance',
      title: 'Task D',
      createdAt: now,
    ),
    TodoItem(
      id: '5',
      categoryId: 'cat_personal',
      title: 'Task E',
      createdAt: now,
    ),
  ];

  group('Category filtering', () {
    test('null filter returns all items', () {
      const String? filter = null;
      final filtered = filter == null
          ? items
          : items.where((t) => t.categoryId == filter).toList();
      expect(filtered.length, 5);
    });

    test('filter by cat_work returns matching items', () {
      const filter = 'cat_work';
      final filtered =
          items.where((t) => t.categoryId == filter).toList();
      expect(filtered.length, 2);
      expect(filtered.every((t) => t.categoryId == 'cat_work'), true);
    });

    test('filter by cat_home returns matching items', () {
      const filter = 'cat_home';
      final filtered =
          items.where((t) => t.categoryId == filter).toList();
      expect(filtered.length, 1);
      expect(filtered.first.title, 'Task B');
    });

    test('filter by nonexistent category returns empty', () {
      const filter = 'cat_nonexistent';
      final filtered =
          items.where((t) => t.categoryId == filter).toList();
      expect(filtered, isEmpty);
    });
  });
}
