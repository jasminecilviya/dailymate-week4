import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/dates.dart';

/// Screens 2 and 3: create a task, or edit one that already exists.
///
/// The same form does both jobs; [task] is only set when editing.
class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key, this.task});

  final Task? task;

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late DateTime _dueDate;
  late TimeOfDay _dueTime;
  late TaskCategory _category;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.task;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _dueDate = existing?.dueAt ?? DateTime.now();
    _dueTime = existing == null
        ? TimeOfDay(hour: (DateTime.now().hour + 1) % 24, minute: 0)
        : TimeOfDay(hour: existing.dueAt.hour, minute: existing.dueAt.minute);
    _category = existing?.category ?? TaskCategory.study;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'When is it due?',
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime,
      helpText: 'Pick a due time',
    );
    if (picked != null) setState(() => _dueTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final dueAt = DateTime(
      _dueDate.year,
      _dueDate.month,
      _dueDate.day,
      _dueTime.hour,
      _dueTime.minute,
    );
    final existing = widget.task;

    final task = existing == null
        ? Task(
            id: 'task-${DateTime.now().microsecondsSinceEpoch}',
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            dueAt: dueAt,
            category: _category,
            createdAt: DateTime.now(),
          )
        : existing.copyWith(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            dueAt: dueAt,
            category: _category,
          );

    await state.saveTask(task);
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(_isEditing ? 'Task updated' : 'Task saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final remindersOn = AppScope.of(context).settings.taskReminders;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit task' : 'Add task'),
        centerTitle: true,
        titleTextStyle: textTheme.titleMedium?.copyWith(fontSize: 17),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(
              _isEditing
                  ? 'Change what you need.'
                  : 'Make room for what matters.',
              style: textTheme.headlineSmall?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 6),
            Text(
              _isEditing
                  ? 'Update the details and save when it looks right.'
                  : 'Add the details. DailyMate will keep you on track.',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            _FieldLabel(text: 'Task title', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: const InputDecoration(
                hintText: 'Prepare economics presentation',
                counterText: '',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give your task a title';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _FieldLabel(text: 'Description', optional: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText:
                    'Outline the key findings, update the slides and rehearse.',
              ),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel(text: 'Due date', required: true),
                      const SizedBox(height: 8),
                      _PickerField(
                        icon: Icons.calendar_today_rounded,
                        label: Dates.shortDate(_dueDate),
                        onTap: _pickDate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FieldLabel(text: 'Due time'),
                      const SizedBox(height: 8),
                      _PickerField(
                        icon: Icons.schedule_rounded,
                        label: Dates.clock(_dueTime),
                        onTap: _pickTime,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _FieldLabel(text: 'Category'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in TaskCategory.values)
                  _CategoryChip(
                    category: category,
                    selected: category == _category,
                    onTap: () => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (remindersOn)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active_outlined,
                      size: 18,
                      color: palette.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'We will remind you 10 minutes before it is due.',
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Save task'),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Fields marked * are required',
                style: textTheme.labelSmall?.copyWith(color: palette.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({
    required this.text,
    this.required = false,
    this.optional = false,
  });

  final String text;
  final bool required;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        text: text,
        style: textTheme.titleSmall?.copyWith(
          fontSize: 13.5,
          letterSpacing: 0.1,
        ),
        children: [
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(
                color: palette.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (optional)
            TextSpan(
              text: '  optional',
              style: textTheme.labelSmall?.copyWith(
                color: palette.muted,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
    );
  }
}

/// A tappable field that looks like an input but opens a date or time picker.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surfaceMuted,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 17, color: palette.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: palette.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final TaskCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: category.label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? category.accent.withValues(alpha: 0.14)
                : palette.surface,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected ? category.accent : palette.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: category.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                category.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? palette.ink : palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
