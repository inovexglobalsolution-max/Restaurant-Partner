import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:restaurant_partner/app/app.dart';

const List<Size> _sizes = [
  Size(320, 568),
  Size(360, 800),
  Size(412, 915),
  Size(800, 1280),
];

void setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Future<void> pumpUntilWelcome(WidgetTester tester) async {
  await tester.pumpWidget(const RestaurantPartnerApp());
  await tester.pump(const Duration(seconds: 3));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  for (final size in _sizes) {
    testWidgets(
      'Splash renders without overflow at ${size.width}x${size.height}',
      (tester) async {
        setViewSize(tester, size);
        await tester.pumpWidget(const RestaurantPartnerApp());
        await tester.pump();

        expect(find.text('OXRO'), findsWidgets);
        expect(find.text('RESTAURANT PARTNER'), findsOneWidget);

        await tester.pump(const Duration(seconds: 3));
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pump();
      },
    );

    testWidgets(
      'Welcome renders without overflow at ${size.width}x${size.height}',
      (tester) async {
        setViewSize(tester, size);
        await pumpUntilWelcome(tester);

        expect(find.text('Restaurant Partner'), findsOneWidget);
        expect(find.text('Get Started'), findsOneWidget);
      },
    );
  }
}
