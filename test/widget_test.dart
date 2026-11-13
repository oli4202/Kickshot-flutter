import 'package:flutter_test/flutter_test.dart';
import 'package:kickshot/main.dart';

void main() {
  testWidgets('KickShot app launches and displays splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const KickShotApp());

    expect(find.text('KickShot'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
  });
}
