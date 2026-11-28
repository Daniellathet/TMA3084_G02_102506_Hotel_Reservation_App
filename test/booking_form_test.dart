import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_reservation_app/booking_form_page.dart';

void main() {
  group('REQ-12: Reserve a room', () {
    Widget createTestWidget() {
      return const MaterialApp(home: BookingFormPage());
    }

    // AC1: Empty form validation
    testWidgets(
      'AC1 - displays errors when Reserve is tapped with all fields empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(find.textContaining('name'), findsWidgets);
        expect(find.textContaining('phone'), findsWidgets);
        expect(find.textContaining('check-in'), findsWidgets);
        expect(find.textContaining('policy'), findsWidgets);
      },
    );

    // AC2: Phone number validation
    testWidgets(
      'AC2 - displays phone error when phone has fewer than 10 digits',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        await tester.enterText(find.byType(TextFormField).at(0), 'John Smith');

        await tester.enterText(find.byType(TextFormField).at(1), '123456789');

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(find.text('Use 10 or 11 digits, numbers only'), findsOneWidget);
      },
    );

    // AC3: Name validation
    testWidgets(
      'AC3 - displays name error when name has fewer than 3 characters',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        await tester.enterText(find.byType(TextFormField).at(0), 'Jo');

        await tester.enterText(find.byType(TextFormField).at(1), '0123456789');

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(
          find.text('Name must have at least 3 characters'),
          findsOneWidget,
        );
      },
    );

    // AC4: Successful reservation
    testWidgets(
      'AC4 - navigates to Choose Your Room with valid booking details',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestWidget());

        await tester.enterText(find.byType(TextFormField).at(0), 'John Smith');

        await tester.enterText(find.byType(TextFormField).at(1), '0123456789');

        // Select a check-in date.
        // Adjust this finder to match your date picker implementation.
        await tester.tap(find.byIcon(Icons.calendar_today));
        await tester.pumpAndSettle();

        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();

        // Accept the booking policy.
        await tester.tap(find.byType(Checkbox));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Reserve'));
        await tester.pumpAndSettle();

        expect(find.text('Choose Your Room'), findsOneWidget);
      },
    );

    // AC5: Clear name validation error
    testWidgets('AC5 - removes name error after entering a valid name', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.text('Reserve'));
      await tester.pumpAndSettle();

      expect(find.text('Name must have at least 3 characters'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'John Smith');

      await tester.pumpAndSettle();

      expect(find.text('Name must have at least 3 characters'), findsNothing);
    });
  });
}
