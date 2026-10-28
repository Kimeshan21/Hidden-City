import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_city/main.dart';

void main() {
  testWidgets('Login screen shows Hidden City branding', (tester) async {
    await tester.pumpWidget(const HiddenCityApp());

    expect(find.text('Hidden City'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });
}
