import 'package:flutter/material.dart';

import '../../models/action_item.dart';

Future<ActionItem?> showActionDialog(
  BuildContext context, {
  ActionItem? existing,
}) async {
  final titleController = TextEditingController(
    text: existing?.title ?? 'Полив',
  );
  final noteController = TextEditingController(
    text: existing?.note ?? 'Додано вручну',
  );
  final result = await showDialog<ActionItem>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(existing == null ? 'Новий запис' : 'Редагувати запис'),
      content: Column(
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
            final item = existing == null
                ? ActionItem.create(title: title, note: note)
                : ActionItem(
                    id: existing.id,
                    title: title,
                    note: note,
                    createdAt: existing.createdAt,
                  );
            Navigator.pop(context, item);
          },
          child: const Text('Зберегти'),
        ),
      ],
    ),
  );
  titleController.dispose();
  noteController.dispose();
  return result;
}
