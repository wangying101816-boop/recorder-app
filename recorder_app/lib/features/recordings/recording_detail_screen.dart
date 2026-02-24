import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../../models/recording.dart';
import '../../models/reminder.dart';
import '../../models/category.dart';
import '../../services/storage_service.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';
import '../reminders/add_reminder_screen.dart';

class RecordingDetailScreen extends StatelessWidget {
  static const String routeName = '/recording/:id';

  final String recordingId;

  const RecordingDetailScreen({super.key, required this.recordingId});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Recording?>(
      future: _loadRecording(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('详情')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final recording = snapshot.data!;
        return _DetailBody(recording: recording);
      },
    );
  }

  Future<Recording?> _loadRecording() async {
    final list = await StorageService().loadRecordings();
    try {
      return list.firstWhere((r) => r.id == recordingId);
    } catch (_) {
      return null;
    }
  }
}

class _DetailBody extends StatefulWidget {
  final Recording recording;

  const _DetailBody({required this.recording});

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  final StorageService _storage = StorageService();
  final ApiService _api = ApiService();
  final AudioPlayer _player = AudioPlayer();
  late Recording _recording;
  List<Reminder> _reminders = [];
  List<Category> _categories = [];
  bool _transcribing = false;

  @override
  void initState() {
    super.initState();
    _recording = widget.recording;
    _loadReminders();
    _loadCategories();
  }

  Future<void> _loadReminders() async {
    final list = await _storage.loadReminders();
    if (mounted) {
      setState(() => _reminders = list.where((r) => r.recordingId == _recording.id).toList());
    }
  }

  Future<void> _loadCategories() async {
    final list = await _storage.loadCategories();
    if (mounted) setState(() => _categories = list);
  }

  Future<void> _refreshRecording() async {
    final list = await _storage.loadRecordings();
    final idx = list.indexWhere((r) => r.id == _recording.id);
    if (idx >= 0 && mounted) setState(() => _recording = list[idx]);
  }

  Future<void> _transcribe() async {
    setState(() => _transcribing = true);
    try {
      final result = await _api.uploadAndTranscribe(_recording.filePath);
      final list = await _storage.loadRecordings();
      final idx = list.indexWhere((r) => r.id == _recording.id);
      if (idx >= 0) {
        list[idx] = list[idx].copyWith(transcript: result.transcript, summary: result.summary);
        await _storage.saveRecordings(list);
        if (mounted) setState(() {
          _recording = list[idx];
          _transcribing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _transcribing = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('转写失败: $e')));
      }
    }
  }

  Future<void> _addReminder() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddReminderScreen(recordingId: _recording.id, recordingTitle: _recording.title),
      ),
    );
    _loadReminders();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  String _formatDuration(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m}:${sec.toString().padLeft(2, '0')}';
  }

  String? _categoryName(String? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == id).name;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_recording.title),
        actions: [
          if (_recording.transcript == null || _recording.transcript!.isEmpty)
            IconButton(
              icon: _transcribing ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.transcribe),
              onPressed: _transcribing ? null : _transcribe,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton.filled(
                  icon: StreamBuilder<PlayerState>(
                    stream: _player.playerStateStream,
                    builder: (context, snapshot) {
                      final state = snapshot.data;
                      final playing = state?.playing ?? false;
                      return Icon(playing ? Icons.pause : Icons.play_arrow);
                    },
                  ),
                  onPressed: () async {
                    if (_player.playing) {
                      await _player.pause();
                    } else {
                      await _player.setFilePath(_recording.filePath);
                      await _player.play();
                    }
                    setState(() {});
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_formatDuration(_recording.durationSeconds), style: Theme.of(context).textTheme.titleMedium),
                      if (_categoryName(_recording.categoryId) != null)
                        Text(_categoryName(_recording.categoryId)!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (_reminders.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('提醒', style: Theme.of(context).textTheme.titleMedium),
                  TextButton.icon(
                    onPressed: _addReminder,
                    icon: const Icon(Icons.add),
                    label: const Text('添加'),
                  ),
                ],
              ),
              ..._reminders.map((r) => ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: Text(r.title),
                    subtitle: Text('${r.dueAt.year}-${r.dueAt.month.toString().padLeft(2, '0')}-${r.dueAt.day.toString().padLeft(2, '0')} ${r.dueAt.hour.toString().padLeft(2, '0')}:${r.dueAt.minute.toString().padLeft(2, '0')}'),
                  )),
              const SizedBox(height: 16),
            ] else
              OutlinedButton.icon(
                onPressed: _addReminder,
                icon: const Icon(Icons.notifications_none),
                label: const Text('添加提醒'),
              ),
            const SizedBox(height: 24),
            if (_recording.summary != null && _recording.summary!.isNotEmpty) ...[
              Text('摘要', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_recording.summary!, style: Theme.of(context).textTheme.bodyMedium),
              ),
              const SizedBox(height: 16),
            ],
            if (_recording.transcript != null && _recording.transcript!.isNotEmpty) ...[
              Text('转写', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(_recording.transcript!, style: Theme.of(context).textTheme.bodyMedium),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
