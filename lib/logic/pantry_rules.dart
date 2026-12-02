import '../models/pantry_item.dart';

// My rules from student ID 202301369
const int soonThreshold = 6; // Rule A: last digit 9 -> 6 days
const List<String> units = ['pcs', 'kg', 'L']; // Rule C: remainder 2 -> Quantity and unit

enum ItemStatus { expired, soon, ok }

// Calendar days between today and the expiry date.
// Both dates are converted to UTC midnight so the time of day
// and daylight saving changes don't affect the result.
int daysLeft(DateTime expiryDate, DateTime today) {
  final e = DateTime.utc(expiryDate.year, expiryDate.month, expiryDate.day);
  final t = DateTime.utc(today.year, today.month, today.day);
  return e.difference(t).inDays;
}

// Status rule: < 0 Expired, 0..threshold Soon, above threshold OK.
ItemStatus statusFor(int days) {
  if (days < 0) return ItemStatus.expired;
  if (days <= soonThreshold) return ItemStatus.soon;
  return ItemStatus.ok;
}

String statusLabel(ItemStatus status) => switch (status) {
      ItemStatus.expired => 'Expired',
      ItemStatus.soon => 'Soon',
      ItemStatus.ok => 'OK',
    };

// "in 3 days", "today", "2 days ago"
String daysText(int days) {
  if (days == 0) return 'today';
  if (days == 1) return 'in 1 day';
  if (days > 1) return 'in $days days';
  if (days == -1) return '1 day ago';
  return '${-days} days ago';
}

// Rule B (second-to-last digit 6, even): by expiry date.
// Fewest days left first; same days left -> A-Z by name.
List<PantryItem> sortItems(List<PantryItem> items, DateTime today) {
  final sorted = List<PantryItem>.from(items); // don't change the original list
  sorted.sort((a, b) {
    final byDays =
        daysLeft(a.expiryDate, today).compareTo(daysLeft(b.expiryDate, today));
    if (byDays != 0) return byDays;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return sorted;
}

// Shows a date as dd/mm/yyyy, e.g. 03/12/2026
String formatDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
