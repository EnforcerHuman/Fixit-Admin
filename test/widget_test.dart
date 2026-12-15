import 'package:fixit_admin/features/auth/data/admin_auth.dart';
import 'package:fixit_admin/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isAdminClaim', () {
    test('reads the admin flag from the token claims', () {
      expect(isAdminClaim(<String, dynamic>{'admin': true}), isTrue);
      expect(isAdminClaim(<String, dynamic>{'admin': false}), isFalse);
      expect(isAdminClaim(<String, dynamic>{'other': true}), isFalse);
      expect(isAdminClaim(<String, dynamic>{}), isFalse);
      expect(isAdminClaim(null), isFalse);
    });
  });

  group('SignInScreen', () {
    testWidgets('refuses to submit without an email and password',
        (WidgetTester tester) async {
      int calls = 0;
      await tester.pumpWidget(MaterialApp(
        home: SignInScreen(onSubmit: (_, __) async => calls++),
      ));

      await tester.tap(find.byKey(const Key('sign-in')));
      await tester.pump();

      expect(calls, 0);
      expect(find.byKey(const Key('error')), findsOneWidget);
      expect(find.text('Enter the admin email address.'), findsOneWidget);
    });

    testWidgets('asks for a password when only the email is filled in',
        (WidgetTester tester) async {
      int calls = 0;
      await tester.pumpWidget(MaterialApp(
        home: SignInScreen(onSubmit: (_, __) async => calls++),
      ));

      await tester.enterText(find.byKey(const Key('email')), 'admin@fixit.app');
      await tester.tap(find.byKey(const Key('sign-in')));
      await tester.pump();

      expect(calls, 0);
      expect(find.text('Enter the password.'), findsOneWidget);
    });

    testWidgets('hands the trimmed email and password to the sign-in call',
        (WidgetTester tester) async {
      String? email;
      String? password;
      await tester.pumpWidget(MaterialApp(
        home: SignInScreen(onSubmit: (e, p) async {
          email = e;
          password = p;
        }),
      ));

      await tester.enterText(
          find.byKey(const Key('email')), '  admin@fixit.app  ');
      await tester.enterText(find.byKey(const Key('password')), 'secret123');
      await tester.tap(find.byKey(const Key('sign-in')));
      await tester.pumpAndSettle();

      expect(email, 'admin@fixit.app');
      expect(password, 'secret123');
    });
  });
}
