import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../onboarding/onboarding_keys.dart';

enum EditScreenResult { deleted }

class EditScreen extends StatefulWidget {
  const EditScreen({super.key, this.checklistId});

  final String? checklistId;

  static const titleFieldKey = ValueKey<String>('checklist-title-field');
  static const actionFieldKey = ValueKey<String>('checklist-action-field');
  static const saveButtonKey = ValueKey<String>('edit-save-button');
  static const deleteButtonKey = ValueKey<String>('edit-delete-button');

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditableItem {
  _EditableItem({required this.id, required this.controller});

  final String id;
  final TextEditingController controller;
}

enum _PendingExitAction { save, discard, cancel }

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _actionController = TextEditingController();
  final List<_EditableItem> _items = [];

  bool _didLoad = false;
  bool _showItemError = false;
  bool _allowPop = false;
  int _itemCounter = 0;
  late String _initialTitle;
  late String _initialAction;
  late List<String> _initialItems;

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

    _captureInitialSnapshot();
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

    return PopScope<EditScreenResult>(
      canPop: _allowPop || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        await _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isEditing ? context.l10n.editChecklist : context.l10n.newChecklist,
          ),
          actions: [
            if (isEditing)
              IconButton(
                key: EditScreen.deleteButtonKey,
                tooltip: context.l10n.delete,
                onPressed: _deleteChecklist,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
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
                  KeyedSubtree(
                    key: OnboardingKeys.editTitleRow,
                    child: _CompactFieldRow(
                      label: context.l10n.titleLabel,
                      child: TextFormField(
                        key: EditScreen.titleFieldKey,
                        controller: _titleController,
                        decoration: InputDecoration(
                          hintText: context.l10n.titlePlaceholder,
                        ),
                        validator: _requiredField,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _CompactFieldRow(
                    label: context.l10n.actionLabel,
                    child: TextFormField(
                      key: EditScreen.actionFieldKey,
                      controller: _actionController,
                      decoration: InputDecoration(
                        hintText: context.l10n.actionPlaceholder,
                      ),
                      validator: _requiredField,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    context.l10n.itemsHeading,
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
                        context.l10n.addAtLeastOneItem,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addItem,
                      icon: const Icon(Icons.add),
                      label: Text(context.l10n.add),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.center,
                    child: _GhostCircleIconButton(
                      buttonKey: EditScreen.saveButtonKey,
                      tooltip: context.l10n.save,
                      icon: Icons.check_rounded,
                      onPressed: _save,
                    ),
                  ),
                  const SizedBox(height: 8),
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
                    onChanged: () => setState(() {}),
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

  Future<void> _save({bool shouldPop = false}) async {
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

    _captureInitialSnapshot();
    if (shouldPop) {
      _allowPop = true;
    }
    Navigator.of(context).pop();
  }

  Future<void> _deleteChecklist() async {
    final state = AppScope.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.deleteChecklistQuestion),
          content: Text(context.l10n.cannotUndo),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: Text(context.l10n.delete),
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

    _allowPop = true;
    navigator.pop(EditScreenResult.deleted);
  }

  Future<void> _confirmExit() async {
    if (!_hasUnsavedChanges) {
      _allowPop = true;
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    final action = await showDialog<_PendingExitAction>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.saveChangesQuestion),
          content: Text(context.l10n.unsavedChangesBody),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_PendingExitAction.cancel),
              child: Text(context.l10n.cancel),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_PendingExitAction.discard),
              child: Text(context.l10n.discard),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_PendingExitAction.save),
              child: Text(context.l10n.save),
            ),
          ],
        );
      },
    );

    switch (action) {
      case _PendingExitAction.save:
        await _save(shouldPop: true);
        return;
      case _PendingExitAction.discard:
        _allowPop = true;
        if (mounted) {
          Navigator.of(context).pop();
        }
        return;
      case _PendingExitAction.cancel:
      case null:
        return;
    }
  }

  bool get _hasUnsavedChanges {
    return _titleController.text != _initialTitle ||
        _actionController.text != _initialAction ||
        !listEquals(_currentItemValues, _initialItems);
  }

  List<String> get _currentItemValues {
    return _items.map((item) => item.controller.text).toList();
  }

  void _captureInitialSnapshot() {
    _initialTitle = _titleController.text;
    _initialAction = _actionController.text;
    _initialItems = _currentItemValues;
  }
}

class _GhostCircleIconButton extends StatelessWidget {
  const _GhostCircleIconButton({
    required this.buttonKey,
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final Key buttonKey;
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: OutlinedButton(
        key: buttonKey,
        onPressed: onPressed,
        style: ButtonStyle(
          fixedSize: const WidgetStatePropertyAll(Size.square(56)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          side: WidgetStateProperty.resolveWith((states) {
            final color = states.contains(WidgetState.disabled)
                ? theme.colorScheme.outlineVariant.withValues(alpha: 0.45)
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.9);
            return BorderSide(color: color, width: 1.2);
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            return states.contains(WidgetState.disabled)
                ? theme.colorScheme.outline.withValues(alpha: 0.4)
                : theme.colorScheme.outline.withValues(alpha: 0.82);
          }),
          overlayColor: WidgetStateProperty.resolveWith((states) {
            if (!states.contains(WidgetState.pressed) &&
                !states.contains(WidgetState.hovered) &&
                !states.contains(WidgetState.focused)) {
              return Colors.transparent;
            }
            return theme.colorScheme.outlineVariant.withValues(alpha: 0.12);
          }),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Icon(icon, size: 28),
      ),
    );
  }
}

class _CompactFieldRow extends StatelessWidget {
  const _CompactFieldRow({required this.label, required this.child});

  static const labelWidth = 60.0;
  static const gap = 12.0;
  static const fieldInsetWidth = labelWidth + gap;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: gap),
        Expanded(child: child),
      ],
    );
  }
}

class _ItemEditorRow extends StatelessWidget {
  const _ItemEditorRow({
    required this.index,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final _EditableItem item;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: _CompactFieldRow.fieldInsetWidth,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ReorderableDragStartListener(
                key: ValueKey<String>('item-drag-${item.id}'),
                index: index,
                child: Tooltip(
                  message: context.l10n.reorderItemTooltip,
                  child: const SizedBox(
                    width: 28,
                    height: 28,
                    child: Icon(Icons.drag_handle_rounded, size: 18),
                  ),
                ),
              ),
              Tooltip(
                message: context.l10n.removeItemTooltip,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkResponse(
                    key: ValueKey<String>('item-remove-${item.id}'),
                    onTap: onRemove,
                    radius: 18,
                    child: const SizedBox(
                      width: 28,
                      height: 28,
                      child: Icon(Icons.close_rounded, size: 16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: TextFormField(
            key: ValueKey<String>('item-field-$index'),
            controller: item.controller,
            decoration: InputDecoration(hintText: context.l10n.itemPlaceholder),
            onChanged: (_) => onChanged(),
          ),
        ),
      ],
    );
  }
}
