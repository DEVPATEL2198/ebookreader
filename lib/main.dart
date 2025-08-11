import 'package:flutter/material.dart';
import 'screens/library_screen.dart';

void main() {
  runApp(const EBookReaderApp());
}

class EBookReaderApp extends StatelessWidget {
  const EBookReaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Book Reader',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const LibraryScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
