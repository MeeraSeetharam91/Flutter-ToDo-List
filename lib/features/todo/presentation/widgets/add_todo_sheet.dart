import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:todo_list/features/category/domain/category_providers.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';
import 'package:todo_list/features/category/presentation/widgets/add_category_sheet.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';
import 'package:todo_list/features/todo/domain/todo_providers.dart';

class AddTodoSheet extends ConsumerStatefulWidget {
  const AddTodoSheet({super.key});

  @override
  ConsumerState<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends ConsumerState<AddTodoSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();

  String? _selectedCategoryId;
  DateTime? _dueDate;
  double? _progress;
  bool _showProgress = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final filterCat = ref.read(selectedCategoryFilterProvider);
      if (filterCat != null) {
        setState(() => _selectedCategoryId = filterCat);
      } else {
        final categories = ref.read(categoryListProvider).value ?? [];
        if (categories.isNotEmpty) {
          setState(() => _selectedCategoryId = categories.first.id);
        }
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final categoriesAsync = ref.watch(categoryListProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 0, 24, bottomInset + 24),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New Task', style: theme.textTheme.titleLarge),
              const SizedBox(height: 20),
              categoriesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error: $e'),
                data: (categories) => _buildCategorySelector(
                  context,
                  categories,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'What needs to be done?',
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Add details...',
                ),
                maxLines: 3,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              _buildDueDatePicker(context),
              const SizedBox(height: 12),
              _buildProgressToggle(context),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.add),
                label: const Text('Add Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(
    BuildContext context,
    List<TodoCategory> categories,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...categories.map((cat) {
              final isSelected = _selectedCategoryId == cat.id;
              return ChoiceChip(
                selected: isSelected,
                showCheckmark: false,
                avatar: null,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(cat.icon, size: 16, color: cat.color),
                    const SizedBox(width: 6),
                    Text(cat.name),
                  ],
                ),
                selectedColor: cat.color.withValues(alpha: 0.2),
                onSelected: (_) {
                  setState(() => _selectedCategoryId = cat.id);
                },
              );
            }),
            ActionChip(
              avatar: Icon(
                Icons.add,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              label: const Text('New'),
              onPressed: () async {
                await showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const AddCategorySheet(),
                );
                if (!mounted) return;
                final updated =
                    ref.read(categoryListProvider).value ?? [];
                if (updated.isNotEmpty && _selectedCategoryId == null) {
                  setState(
                    () => _selectedCategoryId = updated.last.id,
                  );
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDueDatePicker(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _dueDate ?? DateTime.now(),
                firstDate: DateTime.now().subtract(
                  const Duration(days: 365),
                ),
                lastDate: DateTime.now().add(const Duration(days: 730)),
              );
              if (picked != null) {
                setState(() => _dueDate = picked);
              }
            },
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(
              _dueDate != null
                  ? DateFormat.yMMMd().format(_dueDate!)
                  : 'Set Due Date (optional)',
            ),
          ),
        ),
        if (_dueDate != null) ...[
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              Icons.clear,
              color: theme.colorScheme.error,
              size: 20,
            ),
            onPressed: () => setState(() => _dueDate = null),
            tooltip: 'Clear date',
          ),
        ],
      ],
    );
  }

  Widget _buildProgressToggle(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Track Progress', style: theme.textTheme.titleSmall),
            const Spacer(),
            Switch(
              value: _showProgress,
              onChanged: (val) {
                setState(() {
                  _showProgress = val;
                  _progress = val ? 0.0 : null;
                });
              },
            ),
          ],
        ),
        if (_showProgress) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _progress ?? 0.0,
                  min: 0.0,
                  max: 1.0,
                  divisions: 20,
                  label: '${((_progress ?? 0.0) * 100).toInt()}%',
                  onChanged: (val) {
                    setState(() => _progress = val);
                  },
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  '${((_progress ?? 0.0) * 100).toInt()}%',
                  style: theme.textTheme.labelMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category')),
      );
      return;
    }

    final todo = TodoItem(
      id: const Uuid().v4(),
      categoryId: _selectedCategoryId!,
      title: _titleController.text.trim(),
      description: _descController.text.trim().isNotEmpty
          ? _descController.text.trim()
          : null,
      dueDate: _dueDate,
      progress: _progress,
      createdAt: DateTime.now(),
    );

    ref.read(todoListProvider.notifier).addTodo(todo);
    Navigator.of(context).pop();
  }
}
