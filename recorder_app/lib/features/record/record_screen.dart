import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../../models/recording.dart';
import '../../models/category.dart';
import '../../services/recording_service.dart';
import '../../services/storage_service.dart';

class RecordScreen extends StatefulWidget {
  const RecordScreen({super.key});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  final RecordingService _recordingService = RecordingService();
  final StorageService _storage = StorageService();
  int _durationSeconds = 0;
  StreamSubscription<int>? _durationSub;
  bool _permissionGranted = false;

  @override
  void initState() {
    super.initState();
    _requestPermission();
    _durationSub = _recordingService.durationStream.listen((s) {
      if (mounted) setState(() => _durationSeconds = s);
    });
  }

  Future<void> _requestPermission() async {
    final status = await Permission.microphone.request();
    setState(() => _permissionGranted = status.isGranted);
  }

  @override
  void dispose() {
    _durationSub?.cancel();
    _recordingService.dispose();
    super.dispose();
  }

  Future<void> _stopAndSave() async {
    final path = await _recordingService.stopRecording();
    if (!mounted || path == null) return;
    final duration = _durationSeconds;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => _SaveRecordingSheet(
          filePath: path,
          durationSeconds: duration,
          onSaved: () {
            Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_permissionGranted) {
      return Scaffold(
        appBar: AppBar(title: const Text('录音')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mic_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              const Text('需要麦克风权限才能录音'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  await _requestPermission();
                  if (!await Permission.microphone.isGranted) {
                    await openAppSettings();
                  }
                },
                child: const Text('去设置'),
              ),
            ],
          ),
        ),
      );
    }

    final isRecording = _recordingService.isRecording;
    return Scaffold(
      appBar: AppBar(title: const Text('录音')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                isRecording ? Icons.mic : Icons.mic_none,
                size: 120,
                color: isRecording ? Colors.red : Colors.grey,
              ),
              const SizedBox(height: 24),
              Text(
                _formatDuration(_durationSeconds),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontFeatures: [const FontFeature.tabularFigures()],
                    ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isRecording)
                    FilledButton.icon(
                      onPressed: _stopAndSave,
                      icon: const Icon(Icons.stop),
                      label: const Text('停止并保存'),
                      style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    )
                  else
                    FilledButton.icon(
                      onPressed: () async {
                        await _recordingService.startRecording();
                        setState(() => _durationSeconds = 0);
                      },
                      icon: const Icon(Icons.mic),
                      label: const Text('开始录音'),
                    ),
                ],
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
}

class _SaveRecordingSheet extends StatefulWidget {
  final String filePath;
  final int durationSeconds;
  final VoidCallback onSaved;

  const _SaveRecordingSheet({
    required this.filePath,
    required this.durationSeconds,
    required this.onSaved,
  });

  @override
  State<_SaveRecordingSheet> createState() => _SaveRecordingSheetState();
}

class _SaveRecordingSheetState extends State<_SaveRecordingSheet> {
  final StorageService _storage = StorageService();
  final TextEditingController _titleController = TextEditingController();
  String? _selectedCategoryId;
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _titleController.text = '录音 ${DateTime.now().toString().substring(0, 16).replaceAll('-', '/').replaceAll('T', ' ')}';
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final list = await _storage.loadCategories();
    if (mounted) setState(() => _categories = list);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim().isEmpty ? '未命名录音' : _titleController.text.trim();
    final recording = Recording(
      id: const Uuid().v4(),
      filePath: widget.filePath,
      title: title,
      durationSeconds: widget.durationSeconds,
      createdAt: DateTime.now(),
      categoryId: _selectedCategoryId,
    );
    final list = await _storage.loadRecordings();
    list.insert(0, recording);
    await _storage.saveRecordings(list);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('保存录音')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: '标题'),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(labelText: '分类'),
              items: [
                const DropdownMenuItem(value: null, child: Text('未分类')),
                ..._categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
              ],
              onChanged: (v) => setState(() => _selectedCategoryId = v),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _save,
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }
}
