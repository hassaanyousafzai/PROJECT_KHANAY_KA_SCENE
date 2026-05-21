import 'package:flutter_test/flutter_test.dart';
import 'package:khanay_ka_scene/main.dart';

void main() {
  testWidgets('App starts without error', (WidgetTester tester) async {
    await tester.pumpWidget(const KhanayKaSceneApp());
    expect(find.text('KHANAY KA\nSCENE'), findsOneWidget);
  });
}
