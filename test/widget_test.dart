import 'package:flutter_test/flutter_test.dart';
import 'package:pbo_google_ml_kit/main.dart';

void main() {
  testWidgets('renders PBO and ML Kit page', (WidgetTester tester) async {
    await tester.pumpWidget(const PboMlApp());

    expect(find.text('PBO & Google ML Kit'), findsOneWidget);
    expect(find.text('Materi PBO yang Diimplementasikan'), findsOneWidget);
  });
}
