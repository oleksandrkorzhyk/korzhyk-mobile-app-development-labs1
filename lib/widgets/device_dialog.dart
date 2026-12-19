// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_application_1/domain/models/device_model.dart';

class DeviceDialog extends StatefulWidget {
  final DeviceModel? initial;

  const DeviceDialog({super.key, this.initial});

  @override
  State<DeviceDialog> createState() => _DeviceDialogState();
}

class _DeviceDialogState extends State<DeviceDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _roomController;
  late final TextEditingController _valueController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title ?? '');
    _roomController = TextEditingController(text: widget.initial?.room ?? '');
    _valueController = TextEditingController(text: widget.initial?.value ?? '');
    _isActive = widget.initial?.isActive ?? true;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _roomController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;
    return AlertDialog(
      title: Text(isEdit ? 'Редагувати пристрій' : 'Новий пристрій'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Назва пристрою'),
            ),
            TextField(
              controller: _roomController,
              decoration: const InputDecoration(labelText: 'Кімната'),
            ),
            TextField(
              controller: _valueController,
              decoration: const InputDecoration(
                labelText: 'Показник (напр. 22 °C)',
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Увімкнено'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          onPressed: () {
            final title = _titleController.text.trim();
            final room = _roomController.text.trim();
            final value = _valueController.text.trim();
            if (title.isEmpty || room.isEmpty || value.isEmpty) return;

            final result = DeviceModel(
              id:
                  widget.initial?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              title: title,
              room: room,
              isActive: _isActive,
              value: value,
            );
            Navigator.pop(context, result);
          },
          child: Text(isEdit ? 'Зберегти' : 'Додати'),
        ),
      ],
    );
  }
}
