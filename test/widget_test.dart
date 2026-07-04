import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:synergiecm_app/main.dart';

void main() {
  testWidgets('SynergieCM app démarre sans erreur', (WidgetTester tester) async {
    await tester.pumpWidget(const SynergieCMApp());

    // Vérifie simplement que l'app se lance et affiche un widget MaterialApp.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}