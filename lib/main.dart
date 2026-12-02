import 'package:flutter/material.dart';

import 'screens/list_screen.dart';

void main() => runApp(const PocketPantryApp());

class PocketPantryApp extends StatelessWidget {
  const PocketPantryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const ListScreen(),
    );
  }
}