// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:novamarket_pro/main.dart';
import 'package:novamarket_pro/viewmodels/auth_viewmodel.dart';

void main() {
  testWidgets('Login view smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ],
        child: const NovaMarketApp(),
      ),
    );

    // Verify that login view is displayed
    expect(find.text('NovaMarket Pro - Login'), findsOneWidget);
    expect(find.text('Iniciar Sesión'), findsOneWidget);
  });
}
