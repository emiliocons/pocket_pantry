import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/logic/pantry_rules.dart';
import 'package:pocket_pantry/models/pantry_item.dart';

void main() {
  final today = DateTime(2026, 12, 3);
  DateTime inDays(int n) => DateTime(today.year, today.month, today.day + n);
  PantryItem item(String name, int days) => PantryItem(
      id: name, name: name, expiryDate: inDays(days), quantity: 1, unit: 'pcs');

  group('Status rule (threshold = 6 days)', () {
    test('-1 day left is Expired', () {
      expect(statusFor(-1), ItemStatus.expired);
    });
    test('0 days left (today) is Soon', () {
      expect(statusFor(0), ItemStatus.soon);
    });
    test('6 days left (the threshold) is Soon', () {
      expect(statusFor(6), ItemStatus.soon);
    });
    test('7 days left (threshold + 1) is OK', () {
      expect(statusFor(7), ItemStatus.ok);
    });
  });

  group('daysLeft and daysText', () {
    test('counts calendar days, ignoring the time of day', () {
      expect(daysLeft(inDays(3), today), 3);
      expect(daysLeft(DateTime(2026, 12, 2, 23, 59), DateTime(2026, 12, 3, 0, 1)), -1);
    });
    test('days text', () {
      expect(daysText(3), 'in 3 days');
      expect(daysText(0), 'today');
      expect(daysText(-2), '2 days ago');
    });
  });

  group('Sort rule (by expiry date)', () {
    test('fewest days left comes first', () {
      final sorted = sortItems([item('Milk', 5), item('Eggs', -2), item('Rice', 30)], today);
      expect(sorted.map((i) => i.name).toList(), ['Eggs', 'Milk', 'Rice']);
    });
    test('tie-break: same days left are sorted A-Z by name', () {
      final sorted = sortItems(
          [item('Yogurt', 3), item('apple', 3), item('Bread', 3), item('Cheese', 1)], today);
      expect(sorted.map((i) => i.name).toList(), ['Cheese', 'apple', 'Bread', 'Yogurt']);
    });
  });
}