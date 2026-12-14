import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_page.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:integration_test/integration_test.dart';

class _FakeIntegrationAiService implements AiService {
  @override
  Future<String> ask(String prompt) async {
    return 'Recommended boutique hotel near city center for "$prompt".';
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AI concierge end-to-end interaction smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: AiPage(service: _FakeIntegrationAiService())),
    );

    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'quiet room with breakfast');
    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('Recommended boutique hotel'), findsOneWidget);
  });
}
