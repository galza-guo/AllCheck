import 'package:flutter/material.dart';

import '../app_scope.dart';

enum EditScreenResult { deleted }

class EditScreen extends StatefulWidget {
  const EditScreen({
    super.key,
    this.checklistId,
  });

  final String? checklistId;

  static const titleFieldKey = ValueKey<String>('checklist-title-field');
  static const actionFieldKey = ValueKey<String>('checklist-action-field');

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditableItem {
  _EditableItem({
    required this.id,
    required this.controller,
  });

  final String id;
  final TextEditingController controller;
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _actionController = TextEditingController();
  final List<_EditableItem> _items = [];

  bool _didLoad = false;
  bool _showItemError = false;
  int _itemCounter = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didLoad) {
      return;
    }

    _didLoad = true;
    if (widget.checklistId != null) {
      final checklist = AppScope.of(context).checklistById(widget.checklistId!);
      _titleController.text = checklist.title;
      _actionController.text = checklist.actionLabel;
      for (final item in checklist.items) {
        _items.add(
          _EditableItem(
            id: item.id,
            controller: TextEditingController(text: item.label),
          ),
        );
      }
    }

    if (_items.isEmpty) {
      _items.add(_newItem());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _actionController.dispose();
    for (final item in _items) {
      item.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.checklistId != null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit checklist' : 'New checklist'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            buildDefaultDragHandles: false,
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CompactFieldRow(
                  label: 'Title',
                  child: TextFormField(
                    key: EditScreen.titleFieldKey,
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: 'Send Email',
                    ),
                    validator: _requiredField,
                  ),
                ),
                const SizedBox(height: 16),
                _CompactFieldRow(
                  label: 'Action',
                  child: TextFormField(
                    key: EditScreen.actionFieldKey,
                    controller: _actionController,
                    decoration: const InputDecoration(
                      hintText: 'send email',
                    ),
                    validator: _requiredField,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Items',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
              ],
            ),
            footer: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_showItemError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 12),
                    child: Text(
                      'Add at least one item.',
                      style: TextStyle(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _addItem,
                    icon: const Icon(Icons.add),
                    label: const Text('Add'),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _save,
                  child: const Text('Save'),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 20),
                  FilledButton.tonal(
                    onPressed: _deleteChecklist,
                    style: FilledButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      backgroundColor:
                          theme.colorScheme.errorContainer.withValues(alpha: 0.4),
                    ),
                    child: const Text('Delete checklist'),
                  ),
                ],
              ],
            ),
            itemCount: _items.length,
            itemBuilder: (context, index) {
              final item = _items[index];
              return Padding(
                key: ValueKey<String>(item.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: _ItemEditorRow(
                  index: index,
                  item: item,
                  canRemove: _items.length > 1,
                  onChanged: () {
                    if (_showItemError) {
                      setState(() {
                        _showItemError = false;
                      });
                    }
                  },
                  onRemove: _items.length == 1
                      ? null
                      : () => _removeItem(index),
                ),
              );
            },
            onReorder: _reorderItems,
          ),
        ),
      ),
    );
  }

  _EditableItem _newItem([String text = '']) {
    _itemCounter += 1;
    return _EditableItem(
      id: 'item-$_itemCounter',
      controller: TextEditingController(text: text),
    );
  }

  String? _requiredField(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    return null;
  }

  void _addItem() {
    setState(() {
      _items.add(_newItem());
    });
  }

  void _removeItem(int index) {
    final item = _items.removeAt(index);
    item.controller.dispose();
    setState(() {});
  }

  void _reorderItems(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _items.removeAt(oldIndex);
      _items.insert(newIndex, item);
    });
  }

  Future<void> _save() async {
    final hasItem = _items.any(
      (item) => item.controller.text.trim().isNotEmpty,
    );
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!hasItem || !isValid) {
      setState(() {
        _showItemError = !hasItem;
      });
      return;
    }

    final state = AppScope.of(context);
    final itemLabels = _items
        .map((item) => item.controller.text.trim())
        .where((label) => label.isNotEmpty)
        .toList();

    if (widget.checklistId == null) {
      await state.createChecklist(
        title: _titleController.text,
        actionLabel: _actionController.text,
        itemLabels: itemLabels,
      );
    } else {
      await state.updateChecklist(
        checklistId: widget.checklistId!,
        title: _titleController.text,
        actionLabel: _actionController.text,
        itemLabels: itemLabels,
      );
    }

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  Future<void> _deleteChecklist() async {
    final state = AppScope.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete checklist?'),
          content: const Text('This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || widget.checklistId == null) {
      return;
    }

    await state.deleteChecklist(widget.checklistId!);
    if (!mounted) {
      return;
    }

    navigator.pop(EditScreenResult.deleted);
  }
}

class _CompactFieldRow extends StatelessWidget {
  const _CompactFieldRow({
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: child),
      ],
    );
  }
}

class _ItemEditorRow extends StatelessWidget {
  const _ItemEditorRow({
    required this.index,
    required this.item,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final _EditableItem item;
  final bool canRemove;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            '${index + 1}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextFormField(
            key: ValueKey<String>('item-field-$index'),
            controller: item.controller,
            decoration: const InputDecoration(
              hintText: 'Check item',
            ),
            onChanged: (_) => onChanged(),
          ),
        ),
        const SizedBox(width: 8),
        ReorderableDragStartListener(
          key: ValueKey<String>('item-drag-${item.id}'),
          index: index,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Icon(Icons.drag_handle),
          ),
        ),
        IconButton(
          tooltip: 'Remove item',
          onPressed: onRemove,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
