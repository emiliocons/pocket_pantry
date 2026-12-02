import 'package:flutter/material.dart';

import '../data/pantry_storage.dart';
import '../logic/pantry_rules.dart';
import '../models/pantry_item.dart';
import '../widgets/status_chip.dart';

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

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final sorted = sortItems(_items, today); // Rule B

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
                      onTap: () {}, // detail screen comes in step 4
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // add screen comes in step 3
        tooltip: 'Add item',
        child: const Icon(Icons.add),
      ),
    );
  }
}