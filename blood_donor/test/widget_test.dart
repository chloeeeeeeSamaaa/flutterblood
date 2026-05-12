import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:bloodlink/main.dart';
import 'package:bloodlink/providers/auth_provider.dart';
import 'package:bloodlink/providers/donor_provider.dart';
import 'package:bloodlink/providers/request_provider.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => DonorProvider()),
          ChangeNotifierProvider(create: (_) => RequestProvider()),
        ],
        child: const MyApp(),
      ),
    );

    // Wait for widgets to build
    await tester.pumpAndSettle();

    // Verify MaterialApp exists
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}