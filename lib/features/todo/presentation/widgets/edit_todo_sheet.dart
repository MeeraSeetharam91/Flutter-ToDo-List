import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:todo_list/features/category/domain/category_providers.dart';
import 'package:todo_list/features/category/domain/todo_category.dart';
import 'package:todo_list/features/category/presentation/widgets/add_category_sheet.dart';
import 'package:todo_list/features/todo/domain/todo_item.dart';
import 'package:todo_list/features/todo/domain/todo_providers.dart';

class EditTodoSheet extends ConsumerStatefulWidget {
  final TodoItem todo;

  const EditTodoSheet({super.key, required this.todo});

  @override
  ConsumerState<EditTodoSheet> createState() => _EditTodoSheetState();
}

class _EditTodoSheetState extends ConsumerState<EditTodoSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  late String _selectedCategoryId;
  DateTime? _dueDate;
  double? _progress;
  late bool _showProgress;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.todo.title);
    _descController =
        TextEditingController(text: widget.todo.description ?? '');
    _selectedCategoryId = widget.todo.categoryId;
    _dueDate = widget.todo.dueDate;
    _progress = widget.todo.progress;
    _showProgress = widget.todo.progress != null;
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
              Text('Edit Task', style: theme.textTheme.titleLarge),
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
                icon: const Icon(Icons.check),
                label: const Text('Save Changes'),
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
                  _progress = val ? (_progress ?? 0.0) : null;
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

    final descText = _descController.text.trim();
    final updated = widget.todo.copyWith(
      categoryId: _selectedCategoryId,
      title: _titleController.text.trim(),
      description: descText.isNotEmpty ? descText : null,
      dueDate: _dueDate,
      progress: _progress,
      isCompleted: widget.todo.isCompleted,
      clearDescription: descText.isEmpty,
      clearDueDate: _dueDate == null,
      clearProgress: !_showProgress,
    );

    ref.read(todoListProvider.notifier).updateTodo(updated);
    Navigator.of(context).pop();
  }
}
