import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saathi/main.dart';

void main() {
  testWidgets(
      'failed Firebase setup displays an error instead of protected app',
      (tester) async {
    await tester.pumpWidget(const MyApp(firebaseInitialized: false));
    expect(find.text('Unable to initialize Firebase'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('Chat with Panda'), findsNothing);
  });
}
