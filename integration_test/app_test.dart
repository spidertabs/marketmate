// integration_test/app_test.dart
//
// Integration tests for MarketMate.
// These run on a connected emulator or device and exercise the real UI.
//
// Run with:
//   flutter test integration_test/app_test.dart
//
// Or on a specific device:
//   flutter test integration_test/app_test.dart -d <device-id>

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:marketmate/main.dart' as app;

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Tap a widget found by its text label and settle.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Enter text into the first field that has a matching label.
Future<void> enterText(
    WidgetTester tester, String label, String value) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.tap(field.first);
  await tester.enterText(field.first, value);
  await tester.pumpAndSettle();
}

/// Generate a unique email so each test run doesn't collide.
String _uniqueEmail(String prefix) =>
    '$prefix${DateTime.now().millisecondsSinceEpoch}@test.com';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 4 — Authentication
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 4 — Authentication', () {
    testWidgets('Login screen renders correctly', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      expect(find.text('MarketMate'), findsWidgets);
      expect(find.widgetWithText(TextFormField, 'Email'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Password'), findsOneWidget);
      expect(find.text('Log In'), findsOneWidget);
      expect(find.text("Don't have an account?"), findsOneWidget);
    });

    testWidgets('Register screen is reachable from Login', (tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tapText(tester, 'Register');

      expect(find.text('Create Account'), findsWidgets);
      expect(find.widgetWithText(TextFormField, 'Full Name'), findsOneWidget);
    });

    testWidgets('Register with mismatched passwords shows error',
        (tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tapText(tester, 'Register');

      await enterText(tester, 'Full Name', 'Test User');
      await enterText(tester, 'Email', _uniqueEmail('mismatch'));
      await enterText(tester, 'Password', 'abc123');
      await enterText(tester, 'Confirm Password', 'xyz999');

      await tapText(tester, 'Create Account');
      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('Register with short password shows error', (tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tapText(tester, 'Register');

      await enterText(tester, 'Full Name', 'Test User');
      await enterText(tester, 'Email', _uniqueEmail('short'));
      await enterText(tester, 'Password', '123');
      await enterText(tester, 'Confirm Password', '123');

      await tapText(tester, 'Create Account');
      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('Register with valid data navigates to Login', (tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tapText(tester, 'Register');

      await enterText(tester, 'Full Name', 'Valid User');
      await enterText(tester, 'Email', _uniqueEmail('valid'));
      await enterText(tester, 'Password', 'password123');
      await enterText(tester, 'Confirm Password', 'password123');

      await tapText(tester, 'Create Account');

      // Should show success snackbar and return to Login
      expect(find.textContaining('Account created'), findsOneWidget);
    });

    testWidgets('Login with wrong credentials shows error', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      await enterText(tester, 'Email', 'nobody@nowhere.com');
      await enterText(tester, 'Password', 'wrongpass');
      await tapText(tester, 'Log In');

      expect(find.text('Invalid email or password.'), findsOneWidget);
    });

    testWidgets('Login with empty fields shows validation errors',
        (tester) async {
      app.main();
      await tester.pumpAndSettle();
      await tapText(tester, 'Log In');

      expect(find.text('Please enter your email'), findsOneWidget);
    });

    testWidgets('Full register → login flow reaches Home screen',
        (tester) async {
      app.main();
      await tester.pumpAndSettle();

      final email = _uniqueEmail('flowuser');
      const password = 'flow1234';

      // Register
      await tapText(tester, 'Register');
      await enterText(tester, 'Full Name', 'Flow User');
      await enterText(tester, 'Email', email);
      await enterText(tester, 'Password', password);
      await enterText(tester, 'Confirm Password', password);
      await tapText(tester, 'Create Account');
      await tester.pumpAndSettle();

      // Login
      await enterText(tester, 'Email', email);
      await enterText(tester, 'Password', password);
      await tapText(tester, 'Log In');

      // Should land on Home
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Helper: registers + logs in a fresh user, lands on Home
  // ─────────────────────────────────────────────────────────────────────────
  Future<void> registerAndLogin(WidgetTester tester,
      {String name = 'Test User',
      String? email,
      String password = 'pass1234'}) async {
    final resolvedEmail = email ?? _uniqueEmail('user');
    app.main();
    await tester.pumpAndSettle();

    await tapText(tester, 'Register');
    await enterText(tester, 'Full Name', name);
    await enterText(tester, 'Email', resolvedEmail);
    await enterText(tester, 'Password', password);
    await enterText(tester, 'Confirm Password', password);
    await tapText(tester, 'Create Account');
    await tester.pumpAndSettle();

    await enterText(tester, 'Email', resolvedEmail);
    await enterText(tester, 'Password', password);
    await tapText(tester, 'Log In');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 5 — Home Feed
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 5 — Home feed', () {
    testWidgets('Home screen renders bottom nav with 3 tabs', (tester) async {
      await registerAndLogin(tester);

      final nav = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar));
      expect(nav.items.length, 3);
      expect(nav.items[0].label, 'Home');
      expect(nav.items[1].label, 'Sell');
      expect(nav.items[2].label, 'My Listings');
    });

    testWidgets('Empty home shows empty state message', (tester) async {
      await registerAndLogin(tester);
      expect(find.textContaining('No listings yet'), findsOneWidget);
    });

    testWidgets('Logout button is visible on Home', (tester) async {
      await registerAndLogin(tester);
      expect(find.byIcon(Icons.logout), findsOneWidget);
    });

    testWidgets('Logout returns to Login screen', (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();

      expect(find.text('Log In'), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 7 — Sell Item
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 7 — Sell item', () {
    testWidgets('Sell tab navigates to Sell Item screen', (tester) async {
      await registerAndLogin(tester);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();

      expect(find.text('Sell an Item'), findsOneWidget);
    });

    testWidgets('Sell form shows all required fields', (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextFormField, 'Title'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Description'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Price (UGX)'), findsOneWidget);
      expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
    });

    testWidgets('Submitting empty sell form shows validation error',
        (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();

      await tapText(tester, 'Post Item');
      expect(find.text('Enter a title'), findsOneWidget);
    });

    testWidgets('Submitting invalid price shows validation error',
        (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();

      await enterText(tester, 'Title', 'My Item');
      await enterText(tester, 'Price (UGX)', 'abc');
      await tapText(tester, 'Post Item');

      expect(find.text('Enter a valid number'), findsOneWidget);
    });

    testWidgets('Valid sell form posts item and returns to Home with listing',
        (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();

      await enterText(tester, 'Title', 'Samsung TV');
      await enterText(tester, 'Description', 'Great condition 42"');
      await enterText(tester, 'Price (UGX)', '450000');
      await tapText(tester, 'Post Item');

      // Snackbar confirmation
      expect(find.textContaining('listed for sale'), findsOneWidget);
      await tester.pumpAndSettle();

      // Back on Home, item card appears
      expect(find.text('Samsung TV'), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 6 — Item Detail
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 6 — Item detail', () {
    testWidgets('Tapping an item card opens detail screen', (tester) async {
      await registerAndLogin(tester, name: 'Detail Tester');

      // Post an item first
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Blue Bicycle');
      await enterText(tester, 'Price (UGX)', '85000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      // Tap the card
      await tester.tap(find.text('Blue Bicycle'));
      await tester.pumpAndSettle();

      expect(find.text('Blue Bicycle'), findsWidgets);
      expect(find.textContaining('85,000'), findsWidgets);
    });

    testWidgets('Item detail shows Contact Seller button', (tester) async {
      await registerAndLogin(tester, name: 'Contact Test');

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Red Chair');
      await enterText(tester, 'Price (UGX)', '30000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Red Chair'));
      await tester.pumpAndSettle();

      expect(find.text('Contact Seller'), findsOneWidget);
    });

    testWidgets('Contact Seller dialog shows seller info', (tester) async {
      await registerAndLogin(tester, name: 'Grace');

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Old Desk');
      await enterText(tester, 'Price (UGX)', '60000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Old Desk'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Contact Seller');

      expect(find.text('Contact Seller'), findsWidgets);
      expect(find.textContaining('Grace'), findsOneWidget);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 8 — My Listings (edit & delete)
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 8 — My Listings', () {
    testWidgets('My Listings tab is reachable', (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      expect(find.text('My Listings'), findsWidgets);
    });

    testWidgets('My Listings shows empty state when no items', (tester) async {
      await registerAndLogin(tester);
      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      expect(find.textContaining("haven't posted"), findsOneWidget);
    });

    testWidgets('Posted item appears in My Listings', (tester) async {
      await registerAndLogin(tester);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'My Laptop');
      await enterText(tester, 'Price (UGX)', '700000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      expect(find.text('My Laptop'), findsOneWidget);
    });

    testWidgets('Delete item shows confirm dialog', (tester) async {
      await registerAndLogin(tester);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Delete Me');
      await enterText(tester, 'Price (UGX)', '10000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      expect(find.text('Delete Listing'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('Confirming delete removes item from My Listings',
        (tester) async {
      await registerAndLogin(tester);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Gone Item');
      await enterText(tester, 'Price (UGX)', '5000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();

      // Confirm deletion
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(find.text('Gone Item'), findsNothing);
    });

    testWidgets('Edit button opens pre-filled Sell screen in edit mode',
        (tester) async {
      await registerAndLogin(tester);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Editable Item');
      await enterText(tester, 'Price (UGX)', '25000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();

      // Should be in edit mode with pre-filled title
      expect(find.text('Edit Listing'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Title'), findsOneWidget);
    });

    testWidgets('Editing an item updates it in My Listings', (tester) async {
      await registerAndLogin(tester);

      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Original Title');
      await enterText(tester, 'Price (UGX)', '15000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();

      // Clear and re-enter title
      final titleField =
          find.widgetWithText(TextFormField, 'Title').first;
      await tester.tap(titleField);
      await tester.enterText(titleField, 'Updated Title');
      await tester.pumpAndSettle();

      await tapText(tester, 'Update Listing');
      await tester.pumpAndSettle();

      expect(find.text('Updated Title'), findsOneWidget);
      expect(find.text('Original Title'), findsNothing);
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Phase 9 — End-to-end / Polish
  // ─────────────────────────────────────────────────────────────────────────
  group('Phase 9 — End-to-end presentation flow', () {
    testWidgets('Complete demo flow: register → sell → view detail → delete',
        (tester) async {
      app.main();
      await tester.pumpAndSettle();

      final email = _uniqueEmail('demo');

      // 1. Register
      await tapText(tester, 'Register');
      await enterText(tester, 'Full Name', 'Demo User');
      await enterText(tester, 'Email', email);
      await enterText(tester, 'Password', 'demo1234');
      await enterText(tester, 'Confirm Password', 'demo1234');
      await tapText(tester, 'Create Account');
      await tester.pumpAndSettle();

      // 2. Login
      await enterText(tester, 'Email', email);
      await enterText(tester, 'Password', 'demo1234');
      await tapText(tester, 'Log In');
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // 3. Post an item
      await tester.tap(find.byIcon(Icons.add_circle_outline));
      await tester.pumpAndSettle();
      await enterText(tester, 'Title', 'Demo Phone');
      await enterText(tester, 'Description', 'Like new, 6 months old');
      await enterText(tester, 'Price (UGX)', '320000');
      await tapText(tester, 'Post Item');
      await tester.pumpAndSettle();

      // 4. Item visible on Home
      expect(find.text('Demo Phone'), findsOneWidget);

      // 5. View detail
      await tester.tap(find.text('Demo Phone'));
      await tester.pumpAndSettle();
      expect(find.textContaining('320'), findsWidgets);
      expect(find.text('Contact Seller'), findsOneWidget);

      // 6. Go back
      await tester.pageBack();
      await tester.pumpAndSettle();

      // 7. Go to My Listings → delete
      await tester.tap(find.byIcon(Icons.list_alt));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();

      expect(find.textContaining("haven't posted"), findsOneWidget);

      // 8. Logout
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();
      expect(find.text('Log In'), findsOneWidget);
    });
  });
}
