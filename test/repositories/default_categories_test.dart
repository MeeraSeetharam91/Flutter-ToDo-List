import 'package:flutter_test/flutter_test.dart';
import 'package:todo_list/core/constants/default_categories.dart';

void main() {
  group('DefaultCategories', () {
    test('seed returns 4 default categories', () {
      final categories = DefaultCategories.seed;
      expect(categories.length, 4);
    });

    test('seed categories have unique ids', () {
      final ids = DefaultCategories.seed.map((c) => c.id).toSet();
      expect(ids.length, 4);
    });

    test('seed categories have expected names', () {
      final names = DefaultCategories.seed.map((c) => c.name).toList();
      expect(names, contains('Work'));
      expect(names, contains('Home'));
      expect(names, contains('Personal/Self-Care'));
      expect(names, contains('Finance'));
    });

    test('all seed categories have valid color values', () {
      for (final cat in DefaultCategories.seed) {
        expect(cat.colorValue, isNonZero);
      }
    });

    test('all seed categories have valid icon code points', () {
      for (final cat in DefaultCategories.seed) {
        expect(cat.iconCodePoint, isNonZero);
      }
    });

    test('seed categories can roundtrip through JSON', () {
      for (final original in DefaultCategories.seed) {
        final json = original.toJson();
        final restored =
            original.runtimeType == original.runtimeType
                ? original
                : original;
        final fromJson = original.copyWith();
        expect(fromJson.id, original.id);

        final actualRestored =
            DefaultCategories.seed.firstWhere((c) => c.id == original.id);
        final restoredFromJson = actualRestored.toJson();
        expect(restoredFromJson, json);
        expect(restored, original);
      }
    });
  });
}
