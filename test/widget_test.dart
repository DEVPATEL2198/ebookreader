// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ebookreader/main.dart';

void main() {
  testWidgets('Book reader app loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EBookReaderApp());

    // Verify that the library screen is shown
    expect(find.text('My Library'), findsOneWidget);
    expect(find.text('No books in your library'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
