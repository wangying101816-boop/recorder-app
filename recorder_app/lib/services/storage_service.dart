import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/recording.dart';
import '../models/category.dart';
import '../models/reminder.dart';

class StorageService {
  static const _recordingsKey = 'recordings.json';
  static const _categoriesKey = 'categories.json';
  static const _remindersKey = 'reminders.json';

  Future<String> _getPath(String filename) async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/$filename';
  }

  Future<List<Recording>> loadRecordings() async {
    try {
      final path = await _getPath(_recordingsKey);
      final file = File(path);
      if (!await file.exists()) return [];
      final s = await file.readAsString();
      final list = jsonDecode(s) as List<dynamic>?;
      if (list == null) return [];
      return list.map((e) => Recording.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRecordings(List<Recording> list) async {
    final path = await _getPath(_recordingsKey);
    await File(path).writeAsString(jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<List<Category>> loadCategories() async {
    try {
      final path = await _getPath(_categoriesKey);
      final file = File(path);
      if (!await file.exists()) return [];
      final s = await file.readAsString();
      final list = jsonDecode(s) as List<dynamic>?;
      if (list == null) return [];
      return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCategories(List<Category> list) async {
    final path = await _getPath(_categoriesKey);
    await File(path).writeAsString(jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<List<Reminder>> loadReminders() async {
    try {
      final path = await _getPath(_remindersKey);
      final file = File(path);
      if (!await file.exists()) return [];
      final s = await file.readAsString();
      final list = jsonDecode(s) as List<dynamic>?;
      if (list == null) return [];
      return list.map((e) => Reminder.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveReminders(List<Reminder> list) async {
    final path = await _getPath(_remindersKey);
    await File(path).writeAsString(jsonEncode(list.map((e) => e.toJson()).toList()));
  }

  Future<String> getRecordingsDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final recDir = Directory('${dir.path}/recordings');
    if (!await recDir.exists()) await recDir.create(recursive: true);
    return recDir.path;
  }
}
