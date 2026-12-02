# PocketPantry

GIN528 Mobile Programming, Final Exam Part 1 (take-home), Fall 2026/2027

- **Name:** Emilio Constantine
- **Student ID:** 202301369

PocketPantry lets you record the food you have at home and shows what expires soon, so you use it in time.

## My rules (from student ID 202301369)

| Rule | How I got it | Value |
|---|---|---|
| **A. Soon threshold** | Last digit is **9** → table: 4 or 9 → 6 days | **6 days** |
| **B. Sort order** | Second-to-last digit is **6**, which is even | **By expiry date**: fewest days left first; same days left → A–Z by name |
| **C. Extra field** | 2+0+2+3+0+1+3+6+9 = **26**; 26 ÷ 3 = 8 remainder **2** | **Quantity and unit**: whole number > 0 and pcs, kg or L, shown as e.g. `2 kg` |

Status rule with my threshold: `daysLeft < 0` → **Expired**, `0 ≤ daysLeft ≤ 6` → **Soon**, `daysLeft ≥ 7` → **OK**.

The rules live in one place, `lib/logic/pantry_rules.dart` (`soonThreshold`, `sortItems`, `units`), and the app and the tests both use them.

## Framework: Flutter (Dart)

I chose Flutter because:

- it is the framework we used in the course, so I already knew its widgets, forms, navigation and the `http` and `shared_preferences` packages;
- one codebase runs on Android (and iOS and the web), and it builds an Android APK with one command;
- hot reload made it fast to try the screens, and `flutter_test` is built in for the automated tests.

## Features

1. **Status rule**: Expired (red), Soon (orange), OK (green), from calendar days left.
2. **List screen**: name, status label, days text ("in 3 days", "today", "2 days ago") and quantity; sorted by my rule; title shows the count, e.g. `PocketPantry (6)`; empty state `Your pantry is empty`; **+** button opens the add screen.
3. **Add / Edit form**: name required (max 40 characters); expiry date from a date picker (no past dates when adding); quantity (whole number > 0) and unit (pcs, kg, L). Each invalid field shows its own message and nothing is saved until the form is valid.
4. **Barcode lookup**: optional barcode field and **Look up** button calling Open Food Facts. Shows a progress indicator and disables the button while waiting; shows `Product not found` or `No connection, try again`. Test barcode: `3017624010701`.
5. **Detail screen**: all fields, **Edit** and **Delete**; Delete asks `Delete <name>?` with Cancel and Delete.
6. **Persistence**: items are saved on the phone with `shared_preferences` (as JSON) and are still there after closing and reopening the app.
7. **Automated tests**: status rule (−1, 0, 6, 7) and sort rule (including the A–Z tie-break).

## Project structure

```
lib/
  main.dart                 app entry, MaterialApp
  models/pantry_item.dart   PantryItem class + JSON conversion
  logic/pantry_rules.dart   my rules: daysLeft, statusFor, daysText, sortItems
  data/pantry_storage.dart  load/save items with shared_preferences
  data/barcode_service.dart Open Food Facts lookup
  widgets/status_chip.dart  coloured status label
  screens/list_screen.dart  list screen
  screens/edit_screen.dart  add / edit form
  screens/detail_screen.dart detail screen with delete dialog
test/
  pantry_rules_test.dart    automated tests
```

## How to run the app

Requirements: Flutter SDK (stable) and an Android phone or emulator.

```
git clone https://github.com/emiliocons/pocket_pantry.git
cd pocket_pantry
flutter pub get
flutter run
```

Or install the APK on an Android phone (link in the submission).

## How to run the tests

```
flutter test
```

Expected result: `All tests passed!` (8 tests: 4 for the status rule, 2 for days left / days text, 2 for the sort rule).

## Screenshots

| List | Add / Edit form | Detail | Delete dialog |
|---|---|---|---|
| ![List](screenshots/list.jpg) | ![Form](screenshots/form.jpg) | ![Detail](screenshots/detail.jpg) | ![Delete](screenshots/delete.jpg) |

## One thing I would improve

Scan the barcode with the phone camera instead of typing it, and send a notification the day an item becomes **Soon**, so the user does not have to open the app to check.
