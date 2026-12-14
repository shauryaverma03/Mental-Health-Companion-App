import 'package:saathi/pages/dashboard.dart';
import 'package:saathi/pages/privacy_account.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saathi/pages/community.dart';
import 'package:saathi/themes/app_theme.dart';

void main() {
  testWidgets('Release navigation opens Cards at index one', (tester) async {
    int selected = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            bottomNavigationBar: CustomBottomNavBar(
                selectedIndex: 0,
                onItemSelected: (index) => selected = index))));
    expect(find.byIcon(Icons.groups_rounded), findsNothing);
    await tester.tap(find.byIcon(Icons.style_rounded));
    expect(selected, 1);
  });
  testWidgets('Release privacy settings omit deferred services',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyAccountPage()));
    expect(find.text('Community terms'), findsNothing);
    expect(find.text('Withdraw AI consent'), findsNothing);
    expect(find.text('Blocked community users'), findsNothing);
    expect(find.text('Delete account and data'), findsOneWidget);
  });
  testWidgets('Community waits for explicit review before requesting consent',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CommunityPage()));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Review community terms to continue'), findsOneWidget);
    if (const String.fromEnvironment('BACKEND_URL').isEmpty) {
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(find.textContaining('no server connected'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    }
  });

  for (final title in ['Community', 'Affirmations']) {
    testWidgets('$title extends under status bar with a safe title inset',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
        data: const MediaQueryData(padding: EdgeInsets.only(top: 36)),
        child: Scaffold(appBar: AppTheme.dashboardAppBar(title)),
      )));
      expect(tester.getTopLeft(find.text(title)).dy, greaterThanOrEqualTo(36));
      final bar = tester.widget<AppBar>(find.byType(AppBar));
      expect(bar.backgroundColor, AppTheme.backgroundGradient.colors.first);
      expect(bar.systemOverlayStyle?.statusBarColor, Colors.transparent);
    });
  }
}
