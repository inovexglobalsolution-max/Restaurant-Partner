import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:restaurant_partner/app/app.dart';
import 'package:restaurant_partner/app/theme/app_theme.dart';
import 'package:restaurant_partner/features/auth/data/mock_auth_repository.dart';
import 'package:restaurant_partner/features/auth/presentation/screens/login_screen.dart';

const List<Size> _sizes = [
  Size(320, 568),
  Size(360, 800),
  Size(375, 812),
  Size(390, 844),
  Size(412, 915),
  Size(430, 932),
];

void setViewSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

Widget bareApp(Widget home) {
  return MaterialApp(
    theme: OxroTheme.light(),
    home: home,
    debugShowCheckedModeBanner: false,
  );
}

Future<void> pumpUntilOnboardingGone(WidgetTester tester) async {
  await tester.pumpWidget(const RestaurantPartnerApp());
  await tester.pump(const Duration(seconds: 3));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void setSession(WidgetTester tester) {
  SharedPreferences.setMockInitialValues({
    'partner_access_token': 'persisted_token',
    'partner_profile':
        '{"id":"ptr_1","name":"Ravi Sharma","email":"owner@restobite.in","restaurantName":"Royal Kitchens","phone":"9876543210","city":"Chennai","emailVerified":true}',
  });
}

Future<void> completeLoginOtp(WidgetTester tester) async {
  await tester.pumpWidget(
    bareApp(const LoginScreen(repository: MockAuthRepository())),
  );
  await tester.pump();
  await tester.enterText(
    find.byType(TextFormField).first,
    'owner@restobite.in',
  );
  await tester.pump();
  await tester.tap(find.widgetWithText(FilledButton, 'Login'));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();

  final boxes = find.byWidgetPredicate(
    (w) => w is TextField && w.keyboardType == TextInputType.number,
  );
  for (var i = 0; i < 6; i++) {
    await tester.enterText(boxes.at(i), '7');
    await tester.pump();
  }
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  for (final size in _sizes) {
    testWidgets(
      'Login renders without overflow at ${size.width}x${size.height}',
      (tester) async {
        setViewSize(tester, size);
        await tester.pumpWidget(
          bareApp(const LoginScreen(repository: MockAuthRepository())),
        );
        await tester.pump();

        expect(find.text('Welcome Back!'), findsOneWidget);
        expect(find.text('Create a new account?'), findsOneWidget);
        expect(find.text('Continue with Google'), findsOneWidget);
        expect(find.text('Password'), findsNothing);
        expect(find.text('Forgot Password?'), findsNothing);
      },
    );

    testWidgets(
      'Signup renders without overflow at ${size.width}x${size.height}',
      (tester) async {
        setViewSize(tester, size);
        await tester.pumpWidget(
          bareApp(const LoginScreen(repository: MockAuthRepository())),
        );
        await tester.pump();
        await tester.tap(find.text('Create a new account?'));
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.text('Create Your Account'), findsOneWidget);
        expect(find.text('Restaurant Name'), findsOneWidget);
      },
    );
  }

  testWidgets('Login stays disabled until the email is valid', (tester) async {
    setViewSize(tester, const Size(360, 800));
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Check your inbox'), findsNothing);

    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@restobite.in',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Verify your email'), findsOneWidget);
  });

  testWidgets('Login with OTP reaches service selection with mock repository', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@restobite.in',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Verify your email'), findsOneWidget);

    final boxes = find.byWidgetPredicate(
      (w) => w is TextField && w.keyboardType == TextInputType.number,
    );
    expect(boxes, findsNWidgets(6));
    for (var i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '${(i + 3) % 10}');
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('Select the service you want to register for'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('register_delivery_only')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Restaurant Verification'), findsOneWidget);
    expect(find.text('Restaurant Details'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('partner_service_type'), 'delivery_only');
  });

  for (final entry in {
    'register_both': 'both',
    'register_delivery_only': 'delivery_only',
    'register_dining_only': 'dining_only',
  }.entries) {
    testWidgets('Register Now (${entry.value}) saves type and opens KYC', (
      tester,
    ) async {
      setViewSize(tester, const Size(360, 800));
      SharedPreferences.setMockInitialValues({});

      await completeLoginOtp(tester);
      expect(
        find.text('Select the service you want to register for'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.byKey(ValueKey(entry.key)));
      await tester.tap(find.byKey(ValueKey(entry.key)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Restaurant Verification'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('partner_service_type'), entry.value);
    });
  }

  testWidgets('Persistent session: splash restores dashboard directly', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    setSession(tester);
    await pumpUntilOnboardingGone(tester);

    expect(find.text('Welcome Back!'), findsOneWidget);
  });

  testWidgets('Logout clears session and relaunch lands on welcome', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    setSession(tester);
    await pumpUntilOnboardingGone(tester);
    expect(find.text('Welcome Back!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Logout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Welcome Back!'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('partner_access_token'), isNull);
  });

  testWidgets('Signup roundtrip leads to the verification screen', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    await tester.tap(find.text('Create a new account?'));
    await tester.pump();
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ravi Sharma');
    await tester.enterText(fields.at(1), 'ravi@royalkitchens.in');
    await tester.enterText(fields.at(2), 'Royal Kitchens');
    await tester.enterText(fields.at(3), '9876543210');
    await tester.enterText(fields.at(4), 'Chennai');
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Verify your email'), findsOneWidget);

    final boxes = find.byWidgetPredicate(
      (w) => w is TextField && w.keyboardType == TextInputType.number,
    );
    expect(boxes, findsNWidgets(6));
    for (var i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '7');
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      find.text('Select the service you want to register for'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('register_both')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Restaurant Verification'), findsOneWidget);
    expect(find.text('Restaurant Details'), findsOneWidget);
    expect(find.text('Welcome, Ravi Sharma'), findsNothing);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('partner_service_type'), 'both');
  });

  testWidgets('Saved service type skips the selection screen on login', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({
      'partner_service_type': 'dining_only',
    });
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    await tester.enterText(
      find.byType(TextFormField).first,
      'owner@restobite.in',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    final boxes = find.byWidgetPredicate(
      (w) => w is TextField && w.keyboardType == TextInputType.number,
    );
    for (var i = 0; i < 6; i++) {
      await tester.enterText(boxes.at(i), '7');
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('Select the service you want to register for'),
      findsNothing,
    );
    expect(find.text('Restaurant Verification'), findsOneWidget);
  });

  testWidgets('Google button shows configuration message when not configured', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump();

    expect(find.textContaining('not configured'), findsOneWidget);
  });

  testWidgets('Keyboard open does not overflow login layout', (tester) async {
    setViewSize(tester, const Size(360, 800));
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.resetViewInsets);

    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Welcome Back!'), findsOneWidget);
  });
}
