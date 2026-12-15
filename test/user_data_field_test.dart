import 'package:fixit_admin/features/provider_verification/presentation/widgets/user_data_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a data field shows its label and value',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: UseraDataField(label: 'Hourly Pay', value: '450'),
      ),
    ));

    expect(find.text('Hourly Pay'), findsOneWidget);
    expect(find.text('450'), findsOneWidget);
  });

  testWidgets('a data field with no value says so instead of going blank',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: UseraDataField(label: 'Experience'),
      ),
    ));

    expect(find.text('Experience'), findsOneWidget);
    expect(find.text('Not provided'), findsOneWidget);
  });
}
