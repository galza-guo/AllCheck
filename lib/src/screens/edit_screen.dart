import 'package:flutter/material.dart';

import '../app_scope.dart';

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

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _actionController = TextEditingController();
  final List<TextEditingController> _itemControllers = [];

  bool _didLoad = false;
  bool _showItemError = false;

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
        _itemControllers.add(TextEditingController(text: item.label));
      }
    }

    if (_itemControllers.isEmpty) {
      _itemControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _actionController.dispose();
    for (final controller in _itemControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.checklistId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit checklist' : 'New checklist'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              TextFormField(
                key: EditScreen.titleFieldKey,
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Checklist title',
                ),
                validator: _requiredField,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: EditScreen.actionFieldKey,
                controller: _actionController,
                decoration: const InputDecoration(
                  labelText: 'Action phrase',
                  hintText: 'leave home',
                ),
                validator: _requiredField,
              ),
              const SizedBox(height: 24),
              Text(
                'Items',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              for (var index = 0; index < _itemControllers.length; index += 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey<String>('item-field-$index'),
                          controller: _itemControllers[index],
                          decoration: InputDecoration(
                            labelText: 'Item ${index + 1}',
                          ),
                          onChanged: (_) {
                            if (_showItemError) {
                              setState(() {
                                _showItemError = false;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Remove item',
                        onPressed: _itemControllers.length == 1
                            ? null
                            : () => _removeItem(index),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              if (_showItemError)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Add at least one item.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add item'),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _save,
                child: const Text('Save checklist'),
              ),
            ],
          ),
        ),
      ),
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
      _itemControllers.add(TextEditingController());
    });
  }

  void _removeItem(int index) {
    final controller = _itemControllers.removeAt(index);
    controller.dispose();
    setState(() {});
  }

  Future<void> _save() async {
    final hasItem = _itemControllers.any(
      (controller) => controller.text.trim().isNotEmpty,
    );
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!hasItem || !isValid) {
      setState(() {
        _showItemError = !hasItem;
      });
      return;
    }

    final state = AppScope.of(context);
    final itemLabels = _itemControllers
        .map((controller) => controller.text.trim())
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
}
