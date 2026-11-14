import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kickshot/main.dart';

void main() {
  testWidgets('SylhetTurfApp loads Explore screen with turf database', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SylhetTurfApp(),
      ),
    );

    // Let the initial frame and routes settle
    await tester.pumpAndSettle();

    // Verify key UI elements appear
    expect(find.text('Sylhet, BD'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });
}
