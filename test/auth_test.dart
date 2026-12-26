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

/// Taps an onboarding CTA button (rendered with key `oxro_cta_<label>`).
Future<void> tapCta(WidgetTester tester, String label) async {
  final finder = find.byKey(ValueKey('oxro_cta_$label'));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

/// Enters the 6-digit code into the single OTP text field.
Future<void> enterOtp(WidgetTester tester, String otp) async {
  final boxes = find.byWidgetPredicate(
    (w) => w is TextField && w.keyboardType == TextInputType.number,
  );
  expect(boxes, findsOneWidget);
  await tester.ensureVisible(boxes);
  await tester.enterText(boxes, otp);
  await tester.pump();
}

/// Logs in through the email-code flow against the mock repository:
/// email + password -> "Send code" dialog -> OTP -> verify.
Future<void> loginWithOtp(
  WidgetTester tester, {
  String email = 'owner@restobite.in',
  String otp = '777777',
}) async {
  await tester.enterText(
    find.byKey(const ValueKey('oxro_field_loginEmail')),
    email,
  );
  await tester.enterText(
    find.byKey(const ValueKey('oxro_field_loginPassword')),
    'secret123',
  );
  await tester.pump();

  await tapCta(tester, 'Sign In');
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();

  await tester.tap(find.text('Send code'));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();

  expect(find.text('Verify your email'), findsOneWidget);

  await enterOtp(tester, otp);
  await tapCta(tester, 'Verify & Continue');
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
  await tester.pumpAndSettle();
}

Future<void> completeLoginOtp(WidgetTester tester) async {
  await tester.pumpWidget(
    bareApp(const LoginScreen(repository: MockAuthRepository())),
  );
  await tester.pump();
  await loginWithOtp(tester);
}

/// Selects a service card (0 = both, 1 = delivery only, 2 = dining only)
/// and continues to the business-details step.
Future<void> chooseServiceAndContinue(WidgetTester tester, int index) async {
  final card = find.byKey(ValueKey('oxro_service_$index'));
  expect(card, findsOneWidget);
  await tester.ensureVisible(card);
  await tester.pump();
  await tester.tap(card);
  await tester.pump(const Duration(milliseconds: 300));

  await tapCta(tester, 'Continue to Verification');
  await tester.pump(const Duration(milliseconds: 600));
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
        expect(find.text('Create Account'), findsOneWidget);
        expect(find.text('Continue with Google'), findsOneWidget);
        expect(find.text('Password'), findsOneWidget);
        expect(find.text('Forgot Password?'), findsOneWidget);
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
        final createAccount = find.text('Create Account');
        await tester.ensureVisible(createAccount);
        await tester.pump();
        await tester.tap(createAccount);
        await tester.pump();
        await tester.pumpAndSettle();

        expect(find.text('Create Account'), findsWidgets);
        expect(
          find.text('Set up your restaurant partner account'),
          findsOneWidget,
        );
        expect(find.text('Restaurant Name'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'Login with invalid email does not send OTP; valid email reaches verification',
    (tester) async {
      setViewSize(tester, const Size(360, 800));
      await tester.pumpWidget(
        bareApp(const LoginScreen(repository: MockAuthRepository())),
      );
      await tester.pump();

      await tester.enterText(
        find.byKey(const ValueKey('oxro_field_loginEmail')),
        'not-an-email',
      );
      await tester.enterText(
        find.byKey(const ValueKey('oxro_field_loginPassword')),
        'secret123',
      );
      await tester.pump();
      await tapCta(tester, 'Sign In');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Verify your email'), findsNothing);
      expect(find.text('Enter a valid email address'), findsWidgets);

      await tester.enterText(
        find.byKey(const ValueKey('oxro_field_loginEmail')),
        'owner@restobite.in',
      );
      await tester.pump();
      await tapCta(tester, 'Sign In');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      await tester.tap(find.text('Send code'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();

      expect(find.text('Verify your email'), findsOneWidget);
    },
  );

  testWidgets('Login with OTP reaches service selection with mock repository', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    await loginWithOtp(tester);

    expect(
      find.text('Select the service you want to register for'),
      findsOneWidget,
    );

    await chooseServiceAndContinue(tester, 1);

    expect(find.text('Business & Owner Details'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('partner_service_type'), 'delivery_only');
  });

  for (final entry in {
    'both': 0,
    'delivery_only': 1,
    'dining_only': 2,
  }.entries) {
    testWidgets('Register Now (${entry.key}) saves type and opens KYC', (
      tester,
    ) async {
      setViewSize(tester, const Size(360, 800));
      SharedPreferences.setMockInitialValues({});

      await completeLoginOtp(tester);
      expect(
        find.text('Select the service you want to register for'),
        findsOneWidget,
      );

      await chooseServiceAndContinue(tester, entry.value);

      expect(find.text('Business & Owner Details'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('partner_service_type'), entry.key);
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
    await tester.pumpAndSettle();

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Logged Out'), findsOneWidget);

    await tester.tap(find.text('Back to Login'));
    await tester.pumpAndSettle();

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

    final createAccount = find.text('Create Account');
    await tester.ensureVisible(createAccount);
    await tester.pump();
    await tester.tap(createAccount);
    await tester.pump();
    await tester.pumpAndSettle();

    Future<void> fill(String key, String value) async {
      await tester.enterText(find.byKey(ValueKey('oxro_field_$key')), value);
      await tester.pump();
    }

    await fill('owner', 'Ravi Sharma');
    await fill('restaurant', 'Royal Kitchens');
    await fill('email', 'ravi@royalkitchens.in');
    await fill('phone', '9876543210');
    await fill('city', 'Chennai');

    await tapCta(tester, 'Create Account');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Verify your email'), findsOneWidget);

    await enterOtp(tester, '777777');
    await tapCta(tester, 'Verify & Continue');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.pumpAndSettle();

    // Signup verification returns to the login screen; sign in with the
    // same email to continue into service selection.
    expect(find.text('Welcome Back!'), findsOneWidget);
    await loginWithOtp(tester, email: 'ravi@royalkitchens.in');

    expect(
      find.text('Select the service you want to register for'),
      findsOneWidget,
    );

    await chooseServiceAndContinue(tester, 0);

    expect(find.text('Business & Owner Details'), findsOneWidget);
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

    await loginWithOtp(tester);

    expect(
      find.text('Select the service you want to register for'),
      findsNothing,
    );
    expect(find.text('Business & Owner Details'), findsOneWidget);
  });

  testWidgets('Google button shows configuration message when not configured', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    await tester.pumpWidget(
      bareApp(const LoginScreen(repository: MockAuthRepository())),
    );
    await tester.pump();

    final googleButton = find.text('Continue with Google');
    await tester.ensureVisible(googleButton);
    await tester.pump();
    await tester.tap(googleButton);
    await tester.pump(const Duration(milliseconds: 400));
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
