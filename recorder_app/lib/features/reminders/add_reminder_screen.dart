import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../models/reminder.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';

class AddReminderScreen extends StatefulWidget {
  final String recordingId;
  final String recordingTitle;

  const AddReminderScreen({super.key, required this.recordingId, required this.recordingTitle});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  final StorageService _storage = StorageService();
  final TextEditingController _titleController = TextEditingController();
  DateTime _dueAt = DateTime.now().add(const Duration(hours: 1));

  @override
  void initState() {
    super.initState();
    _titleController.text = widget.recordingTitle;
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (date != null) setState(() => _dueAt = DateTime(date.year, date.month, date.day, _dueAt.hour, _dueAt.minute));
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _dueAt.hour, minute: _dueAt.minute),
    );
    if (time != null) setState(() => _dueAt = DateTime(_dueAt.year, _dueAt.month, _dueAt.day, time.hour, time.minute));
  }

  Future<void> _save() async {
    final title = _titleController.text.trim().isEmpty ? '录音提醒' : _titleController.text.trim();
    if (_dueAt.isBefore(DateTime.now())) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请选择将来的时间')));
      return;
    }
    final reminder = Reminder(
      id: const Uuid().v4(),
      recordingId: widget.recordingId,
      title: title,
      dueAt: _dueAt,
      createdAt: DateTime.now(),
    );
    final list = await _storage.loadReminders();
    list.add(reminder);
    await _storage.saveReminders(list);
    await NotificationService.scheduleReminder(reminder);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('提醒已添加')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('添加提醒')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: '标题'),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('日期'),
              subtitle: Text('${_dueAt.year}-${_dueAt.month.toString().padLeft(2, '0')}-${_dueAt.day.toString().padLeft(2, '0')}'),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            ListTile(
              title: const Text('时间'),
              subtitle: Text('${_dueAt.hour.toString().padLeft(2, '0')}:${_dueAt.minute.toString().padLeft(2, '0')}'),
              trailing: const Icon(Icons.access_time),
              onTap: _pickTime,
            ),
            const Spacer(),
            FilledButton(onPressed: _save, child: const Text('保存')),
          ],
        ),
      ),
    );
  }
}
