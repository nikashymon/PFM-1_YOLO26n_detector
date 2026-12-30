import 'package:flutter_test/flutter_test.dart';
import 'package:pfm_app/main.dart';

void main() {
  testWidgets('Кнопка відкриває екран камери', (tester) async {
    await tester.pumpWidget(const PfmApp());
    await tester.tap(find.text('Відкрити камеру'));
    await tester.pumpAndSettle();

    expect(find.byType(CameraScreen), findsOneWidget);
  });
}
