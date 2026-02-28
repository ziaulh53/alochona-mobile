import 'package:flutter_test/flutter_test.dart';
import 'package:alochona_mobile/app.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AlochanaApp());
    expect(find.text('Alochona'), findsOneWidget);
  });
}
