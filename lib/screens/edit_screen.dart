import 'package:flutter/material.dart';

import '../data/barcode_service.dart';
import '../logic/pantry_rules.dart';
import '../models/pantry_item.dart';

// Used for both adding (item == null) and editing (item != null).
class EditScreen extends StatefulWidget {
  final PantryItem? item;
  const EditScreen({super.key, this.item});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _barcodeController = TextEditingController();
  final _barcodeService = BarcodeService();

  DateTime? _expiryDate;
  String? _unit;
  bool _submitted = false; // after the first Save, errors update live
  bool _lookingUp = false;
  String? _lookupMessage;

  bool get _isEditing => widget.item != null;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      // Editing: fill the form with the item's current values.
      _nameController.text = item.name;
      _quantityController.text = item.quantity.toString();
      _barcodeController.text = item.barcode;
      _expiryDate = item.expiryDate;
      _unit = item.unit;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? _today,
      // When adding, past days cannot be picked.
      firstDate: _isEditing ? DateTime(2000) : _today,
      lastDate: DateTime(_today.year + 10),
    );
    if (picked != null) setState(() => _expiryDate = picked);
  }

  Future<void> _lookUp() async {
    final barcode = _barcodeController.text.trim();
    if (barcode.isEmpty) {
      setState(() => _lookupMessage = 'Enter a barcode first');
      return;
    }
    setState(() {
      _lookingUp = true; // shows the spinner and disables the button
      _lookupMessage = null;
    });
    try {
      final name = await _barcodeService.lookUpName(barcode);
      if (!mounted) return;
      if (name == null) {
        setState(() => _lookupMessage = 'Product not found');
      } else {
        _nameController.text = name;
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _lookupMessage = 'No connection, try again');
    } finally {
      if (mounted) setState(() => _lookingUp = false);
    }
  }

  void _save() {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return; // nothing saved if invalid

    final item = PantryItem(
      // Keep the same id when editing; make a new one when adding.
      id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      expiryDate: _expiryDate!,
      quantity: int.parse(_quantityController.text.trim()),
      unit: _unit!,
      barcode: _barcodeController.text.trim(),
    );
    Navigator.pop(context, item); // send the item back to the previous screen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit item' : 'Add item')),
      body: Form(
        key: _formKey,
        autovalidateMode:
            _submitted ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Barcode + Look up button
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _barcodeController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Barcode (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _lookingUp ? null : _lookUp,
                    child: _lookingUp
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Look up'),
                  ),
                ),
              ],
            ),
            if (_lookupMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _lookupMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 16),

            // Name: required, at most 40 characters
            TextFormField(
              controller: _nameController,
              maxLength: 40,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final name = (value ?? '').trim();
                if (name.isEmpty) return 'Name is required';
                if (name.length > 40) return 'Name must be at most 40 characters';
                return null;
              },
            ),
            const SizedBox(height: 8),

            // Expiry date: chosen with a date picker
            FormField<DateTime>(
              validator: (_) {
                if (_expiryDate == null) return 'Choose an expiry date';
                if (!_isEditing && _expiryDate!.isBefore(_today)) {
                  return 'Expiry date cannot be in the past';
                }
                return null;
              },
              builder: (field) => InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Expiry date',
                    border: const OutlineInputBorder(),
                    suffixIcon: const Icon(Icons.calendar_today),
                    errorText: field.errorText,
                  ),
                  child: Text(_expiryDate == null
                      ? 'Tap to choose a date'
                      : formatDate(_expiryDate!)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rule C: quantity (whole number > 0) + unit (pcs, kg or L)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                      errorMaxLines: 2, // show the full error message
                    ),
                    validator: (value) {
                      final q = int.tryParse((value ?? '').trim());
                      if (q == null) return 'Enter a whole number';
                      if (q <= 0) return 'Must be greater than 0';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _unit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                      errorMaxLines: 2,
                    ),
                    items: units
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (u) => setState(() => _unit = u),
                    validator: (u) => u == null ? 'Choose a unit' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            FilledButton(
              onPressed: _save,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
