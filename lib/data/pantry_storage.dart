import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pantry_item.dart';

// Saves the whole list as one JSON string in shared_preferences.
class PantryStorage {
  static const _key = 'pantry_items';

  Future<List<PantryItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return []; // first launch: nothing saved yet
    final list = jsonDecode(text) as List<dynamic>;
    return list
        .map((e) => PantryItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveItems(List<PantryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final text = jsonEncode(items.map((i) => i.toJson()).toList());
    await prefs.setString(_key, text);
  }
}