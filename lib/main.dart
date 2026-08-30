import 'package:flutter/material.dart';
import 'screens/deploy_screen.dart';

void main() {
  runApp(const ZoroApp());
}

class ZoroApp extends StatelessWidget {
  const ZoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zoro NT AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const DeployScreen(),
    );
  }
}
