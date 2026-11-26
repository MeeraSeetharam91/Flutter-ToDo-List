import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_list/features/category/domain/category_providers.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';
import 'package:todo_list/features/category/presentation/widgets/add_category_sheet.dart';

class CategoryFilterBar extends ConsumerWidget {
  const CategoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoryListProvider);
    final selectedId = ref.watch(selectedCategoryFilterProvider);
    final theme = Theme.of(context);

    return categoriesAsync.when(
      loading: () => const SizedBox(
        height: 48,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text('Error loading categories: $e'),
      ),
      data: (categories) => SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: selectedId == null,
                label: const Text('All'),
                onSelected: (_) {
                  ref
                      .read(selectedCategoryFilterProvider.notifier)
                      .select(null);
                },
                selectedColor:
                    theme.colorScheme.primaryContainer,
              ),
            ),
            ...categories.map(
              (cat) => _CategoryChip(category: cat, selectedId: selectedId),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: ActionChip(
                avatar: Icon(
                  Icons.add,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                label: const Text('Add Category'),
                onPressed: () => _showAddCategory(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCategory(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddCategorySheet(),
    );
  }
}

class _CategoryChip extends ConsumerWidget {
  final TodoCategory category;
  final String? selectedId;

  const _CategoryChip({
    required this.category,
    required this.selectedId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = selectedId == category.id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        showCheckmark: false,
        avatar: null,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(category.icon, size: 16, color: category.color),
            const SizedBox(width: 6),
            Text(category.name),
          ],
        ),
        selectedColor: category.color.withValues(alpha: 0.2),
        onSelected: (_) {
          ref
              .read(selectedCategoryFilterProvider.notifier)
              .select(isSelected ? null : category.id);
        },
      ),
    );
  }
}
