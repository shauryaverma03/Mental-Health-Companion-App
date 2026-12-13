import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saathi/pages/cbt/cbt_result.dart';

void main() {
  for (final entry in <int, String>{
    0: 'None',
    4: 'None',
    5: 'Mild Anxiety',
    9: 'Mild Anxiety',
    10: 'Moderate Anxiety',
    14: 'Moderate Anxiety',
    15: 'Severe Anxiety',
    21: 'Severe Anxiety',
  }.entries) {
    testWidgets('GAD-7 score ${entry.key} displays ${entry.value}',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: CBTResultPage(
        phqTotal: 0,
        gadTotal: entry.key,
        phobiaScores: const [0, 0, 0],
        workSocialTotal: 0,
      )));
      expect(
          find.descendant(
              of: find
                  .ancestor(
                      of: find.text('GAD-7 (Anxiety)'),
                      matching: find.byType(Column))
                  .first,
              matching: find.text('Severity: ${entry.value}')),
          findsOneWidget);
    });
  }
}
