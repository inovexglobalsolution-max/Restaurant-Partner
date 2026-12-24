import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:restaurant_partner/app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('Splash screen shows brand and navigates to welcome', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const RestaurantPartnerApp());
    await tester.pump();

    expect(find.text('OXRO'), findsOneWidget);
    expect(find.text('RESTAURANT PARTNER'), findsOneWidget);
    expect(find.text('Cook · Manage · Grow'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Manage Orders Effortlessly'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });
}
