import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/recording.dart';
import '../../models/category.dart';
import '../../services/storage_service.dart';
import 'recording_detail_screen.dart';

class RecordingsListScreen extends StatefulWidget {
  const RecordingsListScreen({super.key});

  @override
  State<RecordingsListScreen> createState() => _RecordingsListScreenState();
}

class _RecordingsListScreenState extends State<RecordingsListScreen> {
  final StorageService _storage = StorageService();
  List<Recording> _recordings = [];
  List<Category> _categories = [];
  String? _filterCategoryId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final recs = await _storage.loadRecordings();
    final cats = await _storage.loadCategories();
    if (mounted) {
      setState(() {
        _recordings = recs;
        _categories = cats;
        _loading = false;
      });
    }
  }

  List<Recording> get _filteredRecordings {
    if (_filterCategoryId == null) return _recordings;
    return _recordings.where((r) => r.categoryId == _filterCategoryId).toList();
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
        title: const Text('录音列表'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriesScreen())).then((_) => _load()),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_categories.isNotEmpty)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('全部'),
                          selected: _filterCategoryId == null,
                          onSelected: (_) => setState(() => _filterCategoryId = null),
                        ),
                        const SizedBox(width: 8),
                        ..._categories.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(c.name),
                              selected: _filterCategoryId == c.id,
                              onSelected: (_) => setState(() => _filterCategoryId = c.id),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _filteredRecordings.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.mic_none, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text('暂无录音', style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: _filteredRecordings.length,
                          itemBuilder: (context, index) {
                            final r = _filteredRecordings[index];
                            return ListTile(
                              leading: const CircleAvatar(child: Icon(Icons.audiotrack)),
                              title: Text(r.title),
                              subtitle: Text(
                                [
                                  _formatDuration(r.durationSeconds),
                                  _categoryName(r.categoryId),
                                  r.summary != null && r.summary!.isNotEmpty ? r.summary!.replaceAll('\n', ' ').substring(0, r.summary!.length > 40 ? 40 : r.summary!.length) : null,
                                ].whereType<String>().join(' · '),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RecordingDetailScreen(recordingId: r.id),
                                ),
                              ).then((_) => _load()),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordScreen())).then((_) => _load()),
        icon: const Icon(Icons.mic),
        label: const Text('录音'),
      ),
    );
  }

  String _formatDuration(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m}:${sec.toString().padLeft(2, '0')}';
  }
}
