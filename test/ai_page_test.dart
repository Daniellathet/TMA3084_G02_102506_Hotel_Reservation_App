import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_page.dart';
import 'package:hotel_reservation_app/ai_service.dart';

class _FakeAiService implements AiService {
  _FakeAiService(this._handler);
  final Future<String> Function(String prompt) _handler;

  @override
  Future<String> ask(String prompt) => _handler(prompt);
}

void main() {
  Widget wrap(AiService service) => MaterialApp(home: AiPage(service: service));

  testWidgets('shows empty state initially and displays answer on success', (
    tester,
  ) async {
    final completer = Completer<String>();
    await tester.pumpWidget(wrap(_FakeAiService((_) => completer.future)));

    expect(find.text('Ask a question to begin.'), findsOneWidget);

    await tester.tap(find.text('Ask'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete('Visit Kuching Waterfront and try Sarawak laksa.');
    await tester.pumpAndSettle();
    expect(
      find.text('Visit Kuching Waterfront and try Sarawak laksa.'),
      findsOneWidget,
    );
  });

  testWidgets('ignores empty prompt', (tester) async {
    var called = false;
    await tester.pumpWidget(
      wrap(
        _FakeAiService((_) async {
          called = true;
          return 'nope';
        }),
      ),
    );

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Ask'));
    await tester.pump();

    expect(called, isFalse);
    expect(find.text('Ask a question to begin.'), findsOneWidget);
  });

  testWidgets('shows AiException message on failure', (tester) async {
    await tester.pumpWidget(
      wrap(_FakeAiService((_) async => throw AiException('AI offline'))),
    );

    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();

    expect(find.text('AI offline'), findsOneWidget);
  });

  testWidgets('shows generic message on unexpected error', (tester) async {
    await tester.pumpWidget(
      wrap(_FakeAiService((_) async => throw Exception('boom'))),
    );

    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong.'), findsOneWidget);
  });
}
