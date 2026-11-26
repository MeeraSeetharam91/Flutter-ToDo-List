import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';

void main() {
  group('TodoCategory', () {
    test('toJson produces valid map', () {
      final cat = TodoCategory(
        id: 'cat-1',
        name: 'Work',
        iconCodePoint: Icons.work_outline.codePoint,
        colorValue: const Color(0xFF4A90D9).toARGB32(),
      );

      final json = cat.toJson();

      expect(json['id'], 'cat-1');
      expect(json['name'], 'Work');
      expect(json['iconCodePoint'], Icons.work_outline.codePoint);
      expect(json['colorValue'], const Color(0xFF4A90D9).toARGB32());
    });

    test('fromJson reconstructs object', () {
      final json = {
        'id': 'cat-2',
        'name': 'Home',
        'iconCodePoint': Icons.home_outlined.codePoint,
        'colorValue': const Color(0xFF66BB6A).toARGB32(),
      };

      final cat = TodoCategory.fromJson(json);

      expect(cat.id, 'cat-2');
      expect(cat.name, 'Home');
      expect(cat.icon, Icons.home_outlined);
      expect(cat.color, const Color(0xFF66BB6A));
    });

    test('roundtrip toJson → fromJson preserves data', () {
      final original = TodoCategory(
        id: 'rt-cat',
        name: 'Finance',
        iconCodePoint: Icons.account_balance_wallet_outlined.codePoint,
        colorValue: const Color(0xFFFFA726).toARGB32(),
      );

      final restored = TodoCategory.fromJson(original.toJson());
      expect(restored, original);
    });

    test('copyWith creates modified copy', () {
      final cat = TodoCategory(
        id: 'cp-1',
        name: 'Old',
        iconCodePoint: Icons.work_outline.codePoint,
        colorValue: const Color(0xFF000000).toARGB32(),
      );

      final updated = cat.copyWith(name: 'New');
      expect(updated.name, 'New');
      expect(updated.id, 'cp-1');
    });

    test('equality and hashCode', () {
      final a = TodoCategory(
        id: 'eq-1',
        name: 'Same',
        iconCodePoint: Icons.star.codePoint,
        colorValue: const Color(0xFFFF0000).toARGB32(),
      );
      final b = TodoCategory(
        id: 'eq-1',
        name: 'Same',
        iconCodePoint: Icons.star.codePoint,
        colorValue: const Color(0xFFFF0000).toARGB32(),
      );
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('icon getter returns correct IconData', () {
      final cat = TodoCategory(
        id: 'icon-1',
        name: 'Test',
        iconCodePoint: Icons.favorite.codePoint,
        colorValue: 0xFFFF0000,
      );
      expect(cat.icon.codePoint, Icons.favorite.codePoint);
      expect(cat.icon.fontFamily, 'MaterialIcons');
    });

    test('color getter returns correct Color', () {
      final cat = TodoCategory(
        id: 'color-1',
        name: 'Test',
        iconCodePoint: Icons.star.codePoint,
        colorValue: 0xFF00FF00,
      );
      expect(cat.color, const Color(0xFF00FF00));
    });
  });
}
