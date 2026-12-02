import 'package:flutter/material.dart';

import '../data/pantry_storage.dart';
import '../logic/pantry_rules.dart';
import '../models/pantry_item.dart';
import '../widgets/status_chip.dart';
import 'detail_screen.dart';
import 'edit_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  final _storage = PantryStorage();
  List<PantryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load(); // read saved items when the app starts
  }

  Future<void> _load() async {
    final items = await _storage.loadItems();
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  // Opens the form; if the user saves, add the new item and save the list.
  Future<void> _addItem() async {
    final newItem = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (context) => const EditScreen()),
    );
    if (newItem == null) return; // user went back without saving
    setState(() => _items.add(newItem));
    await _storage.saveItems(_items);
  }

  // Called by the detail screen after an edit.
  Future<void> _updateItem(PantryItem updated) async {
    setState(() {
      final index = _items.indexWhere((i) => i.id == updated.id);
      if (index != -1) _items[index] = updated;
    });
    await _storage.saveItems(_items);
  }

  // Called by the detail screen after the user confirms Delete.
  Future<void> _deleteItem(PantryItem item) async {
    setState(() => _items.removeWhere((i) => i.id == item.id));
    await _storage.saveItems(_items);
  }

  void _openDetail(PantryItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          item: item,
          onSave: _updateItem,
          onDelete: _deleteItem,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sorted = sortItems(_items, today); // Rule B: by expiry date

    return Scaffold(
      appBar: AppBar(title: Text('PocketPantry (${_items.length})')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : sorted.isEmpty
              ? const Center(child: Text('Your pantry is empty'))
              : ListView.separated(
                  itemCount: sorted.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = sorted[index];
                    final days = daysLeft(item.expiryDate, today);
                    return ListTile(
                      title: Text(item.name),
                      subtitle: Text('${daysText(days)} · ${item.quantityText}'),
                      trailing: StatusChip(status: statusFor(days)),
                      onTap: () => _openDetail(item),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addItem,
        tooltip: 'Add item',
        child: const Icon(Icons.add),
      ),
    );
  }
}
