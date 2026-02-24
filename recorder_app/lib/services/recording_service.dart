import 'dart:async';
import 'package:record/record.dart';
import 'package:path/path.dart' as p;
import 'storage_service.dart';

class RecordingService {
  final AudioRecorder _recorder = AudioRecorder();
  final StorageService _storage = StorageService();
  bool _isRecording = false;
  String? _currentPath;
  DateTime? _startTime;
  final StreamController<int> _durationController = StreamController<int>.broadcast();
  Timer? _durationTimer;

  bool get isRecording => _isRecording;
  Stream<int> get durationStream => _durationController.stream;

  Future<bool> requestPermission() async {
    return await _recorder.hasPermission();
  }

  Future<void> startRecording() async {
    if (_isRecording) return;
    final dir = await _storage.getRecordingsDirectory();
    final name = 'rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _currentPath = p.join(dir, name);
    _startTime = DateTime.now();
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, sampleRate: 44100, numChannels: 1), path: _currentPath!);
    _isRecording = true;
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_startTime != null) _durationController.add(DateTime.now().difference(_startTime!).inSeconds);
    });
  }

  Future<String?> stopRecording() async {
    if (!_isRecording || _currentPath == null) return null;
    _durationTimer?.cancel();
    _durationTimer = null;
    await _recorder.stop();
    _isRecording = false;
    final path = _currentPath;
    _currentPath = null;
    _startTime = null;
    return path;
  }

  Future<int?> getLastDurationSeconds() async {
    if (_startTime == null) return null;
    return DateTime.now().difference(_startTime!).inSeconds;
  }

  void dispose() {
    _durationController.close();
  }
}
