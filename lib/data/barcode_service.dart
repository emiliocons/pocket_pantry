import 'dart:convert';

import 'package:http/http.dart' as http;

// Calls Open Food Facts to find a product name from a barcode.
class BarcodeService {
  // Returns the product name, or null if the product is not found.
  // Throws an exception if there is no internet or the request fails.
  Future<String?> lookUpName(String barcode) async {
    final url = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name');
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 404) return null; // unknown barcode
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['status'] == 0) return null; // status 0 = not found

    final product = data['product'] as Map<String, dynamic>?;
    final name = (product?['product_name'] as String?)?.trim() ?? '';
    if (name.isEmpty) return null; // found, but it has no name

    return name.length > 40 ? name.substring(0, 40) : name; // name limit is 40
  }
}
