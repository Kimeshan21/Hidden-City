import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/main.dart';

void main() {
  testWidgets('Login screen shows Hidden City branding', (tester) async {
    await tester.pumpWidget(const HiddenCityApp());

    expect(find.text('HIDDEN CITY'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });
}
