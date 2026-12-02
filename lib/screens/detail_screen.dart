import 'package:flutter/material.dart';

import '../logic/pantry_rules.dart';
import '../models/pantry_item.dart';
import '../widgets/status_chip.dart';
import 'edit_screen.dart';

// Shows all fields of one item, with Edit and Delete buttons.
// The list screen passes onSave / onDelete so it can update and save its list.
class DetailScreen extends StatefulWidget {
  final PantryItem item;
  final Future<void> Function(PantryItem item) onSave;
  final Future<void> Function(PantryItem item) onDelete;

  const DetailScreen({
    super.key,
    required this.item,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late PantryItem _item = widget.item; // updated after an edit

  Future<void> _edit() async {
    final updated = await Navigator.push<PantryItem>(
      context,
      MaterialPageRoute(builder: (context) => EditScreen(item: _item)),
    );
    if (updated == null) return; // user went back without saving
    await widget.onSave(updated);
    if (!mounted) return;
    setState(() => _item = updated);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${_item.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return; // Cancel or tapped outside: keep the item
    await widget.onDelete(_item);
    if (!mounted) return;
    Navigator.pop(context); // back to the list
  }

  Widget _row(String label, Widget value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: value),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = daysLeft(_item.expiryDate, DateTime.now());

    return Scaffold(
      appBar: AppBar(title: const Text('Item details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row('Name', Text(_item.name)),
          _row(
            'Status',
            Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(status: statusFor(days)),
            ),
          ),
          _row('Expiry date',
              Text('${formatDate(_item.expiryDate)} (${daysText(days)})')),
          _row('Quantity', Text(_item.quantityText)),
          _row('Barcode', Text(_item.barcode.isEmpty ? '—' : _item.barcode)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('Delete', style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
