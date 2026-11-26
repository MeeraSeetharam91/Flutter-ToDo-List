import 'package:flutter_test/flutter_test.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';

void main() {
  final now = DateTime(2026, 1, 15, 10, 30);

  group('TodoItem', () {
    test('toJson produces valid map', () {
      final item = TodoItem(
        id: 'test-1',
        categoryId: 'cat_work',
        title: 'Write tests',
        description: 'Unit tests for models',
        dueDate: now,
        progress: 0.5,
        isCompleted: false,
        createdAt: now,
      );

      final json = item.toJson();

      expect(json['id'], 'test-1');
      expect(json['categoryId'], 'cat_work');
      expect(json['title'], 'Write tests');
      expect(json['description'], 'Unit tests for models');
      expect(json['dueDate'], now.toIso8601String());
      expect(json['progress'], 0.5);
      expect(json['isCompleted'], false);
      expect(json['createdAt'], now.toIso8601String());
    });

    test('fromJson reconstructs object', () {
      final json = {
        'id': 'test-2',
        'categoryId': 'cat_home',
        'title': 'Clean house',
        'description': null,
        'dueDate': null,
        'progress': null,
        'isCompleted': true,
        'createdAt': now.toIso8601String(),
      };

      final item = TodoItem.fromJson(json);

      expect(item.id, 'test-2');
      expect(item.categoryId, 'cat_home');
      expect(item.title, 'Clean house');
      expect(item.description, isNull);
      expect(item.dueDate, isNull);
      expect(item.progress, isNull);
      expect(item.isCompleted, true);
      expect(item.createdAt, now);
    });

    test('roundtrip toJson → fromJson preserves data', () {
      final original = TodoItem(
        id: 'rt-1',
        categoryId: 'cat_finance',
        title: 'Pay bills',
        description: 'Electric and water',
        dueDate: DateTime(2026, 2, 1),
        progress: 0.75,
        isCompleted: false,
        createdAt: now,
      );

      final restored = TodoItem.fromJson(original.toJson());
      expect(restored, original);
    });

    test('copyWith creates modified copy', () {
      final item = TodoItem(
        id: '1',
        categoryId: 'cat_work',
        title: 'Original',
        createdAt: now,
      );

      final updated = item.copyWith(title: 'Updated', isCompleted: true);

      expect(updated.id, '1');
      expect(updated.title, 'Updated');
      expect(updated.isCompleted, true);
      expect(updated.categoryId, 'cat_work');
    });

    test('copyWith clearDescription sets null', () {
      final item = TodoItem(
        id: '1',
        categoryId: 'cat_work',
        title: 'Task',
        description: 'Has desc',
        createdAt: now,
      );

      final cleared = item.copyWith(clearDescription: true);
      expect(cleared.description, isNull);
    });

    test('equality works for identical objects', () {
      final a = TodoItem(
        id: 'eq-1',
        categoryId: 'cat_work',
        title: 'Same',
        createdAt: now,
      );
      final b = TodoItem(
        id: 'eq-1',
        categoryId: 'cat_work',
        title: 'Same',
        createdAt: now,
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });
}
