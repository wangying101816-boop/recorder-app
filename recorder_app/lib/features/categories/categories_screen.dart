import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../services/storage_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final StorageService _storage = StorageService();
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _storage.loadCategories();
    if (mounted) setState(() => _categories = list);
  }

  Future<void> _addOrEdit([Category? existing]) async {
    final nameController = TextEditingController(text: existing?.name);
    final isNew = existing == null;
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isNew ? '新建分类' : '编辑分类'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: '名称'),
          autofocus: true,
          onSubmitted: (v) => Navigator.pop(context, v.trim()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(context, nameController.text.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;
    if (isNew) {
      _categories.add(Category(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: result,
        order: _categories.length,
      ));
    } else {
      final idx = _categories.indexWhere((c) => c.id == existing.id);
      if (idx >= 0) _categories[idx] = existing.copyWith(name: result);
    }
    await _storage.saveCategories(_categories);
    setState(() {});
  }

  Future<void> _delete(Category c) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除分类'),
        content: Text('确定删除「${c.name}」？录音不会被删除，将变为未分类。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), style: FilledButton.styleFrom(backgroundColor: Colors.red), child: const Text('删除')),
        ],
      ),
    );
    if (confirm != true) return;
    _categories.removeWhere((x) => x.id == c.id);
    await _storage.saveCategories(_categories);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('分类管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addOrEdit(),
          ),
        ],
      ),
      body: _categories.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder_open, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('暂无分类', style: TextStyle(color: Colors.grey[600])),
                  const SizedBox(height: 24),
                  FilledButton.icon(onPressed: () => _addOrEdit(), icon: const Icon(Icons.add), label: const Text('新建分类')),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final c = _categories[index];
                return ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(c.name),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _addOrEdit(c);
                      if (v == 'delete') _delete(c);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('编辑')),
                      const PopupMenuItem(value: 'delete', child: Text('删除')),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
