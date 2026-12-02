// One food item in the pantry.
class PantryItem {
  final String id;
  final String name;
  final DateTime expiryDate;
  final int quantity; // Rule C: whole number > 0
  final String unit; // Rule C: 'pcs', 'kg' or 'L'
  final String barcode; // optional, '' if none

  const PantryItem({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.quantity,
    required this.unit,
    this.barcode = '',
  });

  // Shown in the list, e.g. "2 kg"
  String get quantityText => '$quantity $unit';

  // Converts the item to a Map so it can be saved as JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'expiryDate': expiryDate.toIso8601String(),
        'quantity': quantity,
        'unit': unit,
        'barcode': barcode,
      };

  // Rebuilds an item from saved JSON.
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
        id: json['id'] as String,
        name: json['name'] as String,
        expiryDate: DateTime.parse(json['expiryDate'] as String),
        quantity: json['quantity'] as int,
        unit: json['unit'] as String,
        barcode: (json['barcode'] as String?) ?? '',
      );
}