import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:todo_list/features/category/domain/category_providers.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';
import 'package:todo_list/features/todo/domain/todo_providers.dart';
import 'package:todo_list/features/todo/presentation/widgets/edit_todo_sheet.dart';

class TodoCard extends ConsumerWidget {
  final TodoItem todo;
  final int index;

  const TodoCard({
    super.key,
    required this.todo,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoryListProvider).value ?? [];
    final category = categories.cast<TodoCategory?>().firstWhere(
          (c) => c?.id == todo.categoryId,
          orElse: () => null,
        );

    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      confirmDismiss: (_) async {
        final notifier = ref.read(todoListProvider.notifier);
        final allTodos = ref.read(todoListProvider).value ?? [];
        final originalIndex =
            allTodos.indexWhere((t) => t.id == todo.id);
        final deletedItem = todo;
        final messenger = ScaffoldMessenger.of(context);

        await notifier.deleteTodo(todo.id);

        messenger
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text('"${deletedItem.title}" deleted'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () {
                  notifier.undoDelete(deletedItem, originalIndex);
                },
              ),
            ),
          );
        return false;
      },
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => EditTodoSheet(todo: todo),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: todo.isCompleted,
                  onChanged: (_) {
                    ref
                        .read(todoListProvider.notifier)
                        .toggleComplete(todo.id);
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              todo.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                decoration: todo.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: todo.isCompleted
                                    ? theme.colorScheme.onSurface
                                        .withValues(alpha: 0.5)
                                    : null,
                              ),
                            ),
                          ),
                          if (category != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    category.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    category.icon,
                                    size: 14,
                                    color: category.color,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    category.name,
                                    style:
                                        theme.textTheme.labelSmall?.copyWith(
                                      color: category.color,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (todo.description != null &&
                          todo.description!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (todo.dueDate != null)
                            _DateLabel(dueDate: todo.dueDate!),
                          if (todo.progress != null) ...[
                            if (todo.dueDate != null)
                              const SizedBox(width: 12),
                            _ProgressIndicator(progress: todo.progress!),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateLabel extends StatelessWidget {
  final DateTime dueDate;

  const _DateLabel({required this.dueDate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final isOverdue = dueDate.isBefore(DateTime(now.year, now.month, now.day));
    final formatted = DateFormat.MMMd().format(dueDate);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.calendar_today,
          size: 14,
          color: isOverdue
              ? theme.colorScheme.error
              : theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          formatted,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isOverdue
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ProgressIndicator extends StatelessWidget {
  final double progress;

  const _ProgressIndicator({required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (progress * 100).toInt();

    return Expanded(
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor:
                    theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$percent%',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
