import 'package:material_ui/material_ui.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';

class DefaultCategories {
  DefaultCategories._();

  static List<TodoCategory> get seed => [
        TodoCategory(
          id: 'cat_work',
          name: 'Work',
          iconCodePoint: Icons.work_outline.codePoint,
          colorValue: const Color(0xFF4A90D9).toARGB32(),
        ),
        TodoCategory(
          id: 'cat_home',
          name: 'Home',
          iconCodePoint: Icons.home_outlined.codePoint,
          colorValue: const Color(0xFF66BB6A).toARGB32(),
        ),
        TodoCategory(
          id: 'cat_personal',
          name: 'Personal/Self-Care',
          iconCodePoint: Icons.favorite_outline.codePoint,
          colorValue: const Color(0xFFEF5350).toARGB32(),
        ),
        TodoCategory(
          id: 'cat_finance',
          name: 'Finance',
          iconCodePoint: Icons.account_balance_wallet_outlined.codePoint,
          colorValue: const Color(0xFFFFA726).toARGB32(),
        ),
      ];
}
