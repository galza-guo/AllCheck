import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../l10n.dart';
import '../models/checklist.dart';
import '../models/checklist_item.dart';
import '../theme/app_layout.dart';
import '../widgets/app_page.dart';

Future<bool?> showRunItemSheet(
  BuildContext context,
  Checklist checklist, {
  ChecklistItem? item,
  bool futureOnly = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _RunItemSheet(checklist, item, futureOnly),
  );
}

class _RunItemSheet extends StatefulWidget {
  const _RunItemSheet(this.checklist, this.item, this.futureOnly);
  final Checklist checklist;
  final ChecklistItem? item;
  final bool futureOnly;
  @override
  State<_RunItemSheet> createState() => _RunItemSheetState();
}

class _RunItemSheetState extends State<_RunItemSheet> {
  late final _text = TextEditingController(text: widget.item?.label);
  late bool _keep =
      widget.item != null &&
      !widget.checklist.run.temporaryIds.contains(widget.item!.id);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save({bool remove = false}) async {
    if (_busy || (!remove && _text.text.trim().isEmpty)) return;
    final state = AppScope.of(context);
    final checklist = widget.checklist;
    final label = _text.text.trim();
    final l = context.l10n;
    final compare = widget.futureOnly
        ? checklist.items
        : [...checklist.runItems, if (_keep) ...checklist.items];
    if (!remove &&
        compare.any((i) => i.id != widget.item?.id && i.label == label)) {
      setState(() => _error = l.alreadyOnList);
      return;
    }
    setState(() => _busy = true);
    final saved = widget.futureOnly
        ? await state.addToFutureChecks(checklist.id, label)
        : await state.saveRunItem(
            checklist.id,
            runId: checklist.run.id,
            label: label,
            itemId: widget.item?.id,
            keep: _keep,
            remove: remove,
          );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = l.listChanged;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: AppSheetFrame(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppLayout.gutter,
            AppLayout.space20,
            AppLayout.gutter,
            AppLayout.space20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.futureOnly) ...[
                Text(
                  l.futureHint,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppLayout.space16),
              ],
              TextField(
                key: const ValueKey('run-item-input'),
                controller: _text,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: l.itemPlaceholder,
                  errorText: _error,
                  errorMaxLines: 3,
                  suffixIcon: IconButton(
                    onPressed: _busy ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    tooltip: l.cancel,
                  ),
                ),
                onChanged: (_) => setState(() => _error = null),
                onSubmitted: (_) => _save(),
              ),
              if (!widget.futureOnly) ...[
                const SizedBox(height: AppLayout.space12),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: false,
                      label: Text(l.thisTimeOnly, textAlign: TextAlign.center),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text(l.everyTime, textAlign: TextAlign.center),
                    ),
                  ],
                  selected: {_keep},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      setState(() => _keep = selection.first),
                ),
              ],
              const SizedBox(height: AppLayout.space16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.item != null)
                    TextButton(
                      onPressed: _busy ? null : () => _save(remove: true),
                      child: Text(
                        l.removeItemTooltip,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  Flexible(
                    child: FilledButton(
                      key: const ValueKey('save-run-item'),
                      onPressed: _busy || _text.text.trim().isEmpty
                          ? null
                          : _save,
                      child: Text(
                        widget.futureOnly
                            ? l.addFuture
                            : widget.item == null
                            ? l.add
                            : l.save,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
