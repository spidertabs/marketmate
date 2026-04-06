// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:marketmate/main.dart';

Widget _buildApp() {
  return ChangeNotifierProvider(
    create: (_) => SessionProvider(),
    child: const MarketMateApp(),
  );
}

void main() {
  testWidgets('App shows MarketMate branding on login screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    expect(find.text('MarketMate'), findsOneWidget);
    expect(find.text('Buy & Sell with your community'), findsOneWidget);
  });

  testWidgets('Login screen has Email and Password fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNWidgets(2));
  });

  testWidgets('Login screen has Log In button', (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    expect(find.text('Log In'), findsOneWidget);
  });

  testWidgets('Login screen has Register link', (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    expect(find.text('Register'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);
  });

  testWidgets('Login screen has storefront icon', (WidgetTester tester) async {
    await tester.pumpWidget(_buildApp());
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.storefront), findsOneWidget);
  });

  testWidgets('SessionProvider starts logged out', (WidgetTester tester) async {
    final session = SessionProvider();
    expect(session.isLoggedIn, isFalse);
    expect(session.currentUser, isNull);
  });

  testWidgets('SessionProvider notifies listeners on logout',
      (WidgetTester tester) async {
    final session = SessionProvider();
    int notifyCount = 0;
    session.addListener(() => notifyCount++);
    session.logout();
    expect(notifyCount, 1);
    expect(session.isLoggedIn, isFalse);
  });
}