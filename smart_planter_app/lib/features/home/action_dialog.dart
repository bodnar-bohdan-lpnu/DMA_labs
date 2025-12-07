import 'package:flutter/material.dart';

import '../../models/action_item.dart';

Future<ActionItem?> showActionDialog(
  BuildContext context, {
  ActionItem? existing,
}) {
  return showDialog<ActionItem>(
    context: context,
    builder: (_) => _ActionDialog(existing: existing),
  );
}

class _ActionDialog extends StatefulWidget {
  const _ActionDialog({this.existing});

  final ActionItem? existing;

  @override
  State<_ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<_ActionDialog> {
  late final TextEditingController titleController;
  late final TextEditingController noteController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(
      text: widget.existing?.title ?? 'Полив',
    );
    noteController = TextEditingController(
      text: widget.existing?.note ?? 'Додано вручну',
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Новий запис' : 'Редагувати запис'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Назва'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Нотатка'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Скасувати'),
        ),
        TextButton(
          onPressed: () {
            final title = titleController.text.trim();
            final note = noteController.text.trim();
            if (title.isEmpty) return;
            final item = widget.existing == null
                ? ActionItem.create(title: title, note: note)
                : ActionItem(
                    id: widget.existing!.id,
                    title: title,
                    note: note,
                    createdAt: widget.existing!.createdAt,
                  );
            Navigator.pop(context, item);
          },
          child: const Text('Зберегти'),
        ),
      ],
    );
  }
}
