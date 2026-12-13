import 'package:flutter_test/flutter_test.dart';
import 'package:target_tabung/main.dart';

void main() {
  testWidgets('Target Tabung app smoke test', (WidgetTester tester) async {
    // Bangun aplikasi TargetTabungApp
    await tester.pumpWidget(const TargetTabungApp());

    // Pastikan judul aplikasi muncul di layar utama
    expect(find.text('Target Tabung'), findsOneWidget);
  });
}