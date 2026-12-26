import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurant_partner/features/auth/data/mock_auth_repository.dart';
import 'package:restaurant_partner/features/auth/presentation/screens/login_screen.dart';
import 'package:restaurant_partner/features/onboarding/oxro_partner_onboarding.dart';
import 'package:restaurant_partner/features/dashboard/presentation/screens/home_dashboard_screen.dart';
import 'package:restaurant_partner/features/welcome/presentation/screens/welcome_screen.dart';
import 'package:restaurant_partner/features/verification/presentation/screens/documentation_verification_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('Existing welcome route uses converted three-slide UI', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.byType(OxroPartnerOnboarding), findsOneWidget);
    expect(find.text('Manage Orders Effortlessly'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Grow Your Business'), findsOneWidget);
    await tester.ensureVisible(find.text('Get Started'));
    await tester.tap(find.text('Get Started'));
    await tester.pump();
    expect(find.text('Welcome Back!'), findsOneWidget);
  });
  testWidgets('Converted login uses existing OTP repository', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen(repository: MockAuthRepository())));
    final email = find.byKey(const ValueKey('oxro_field_loginEmail'));
    await tester.ensureVisible(email);
    await tester.enterText(email, 'owner@example.com');
    await tester.enterText(find.byKey(const ValueKey('oxro_field_loginPassword')), 'secret123');
    await tester.pump();
    final signIn = find.byKey(const ValueKey('oxro_cta_Sign In'));
    await tester.ensureVisible(signIn);
    await tester.pump();
    await tester.tap(signIn);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Verify your email'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Welcome View Demo opens home dashboard directly', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    await tester.pump();
    final demo = find.byKey(const ValueKey('oxro_demo_button'));
    expect(demo, findsOneWidget);
    expect(find.text('View Demo'), findsOneWidget);
    await tester.ensureVisible(demo);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(demo);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.byType(HomeDashboardScreen), findsOneWidget);
    expect(find.byType(OxroPartnerOnboarding), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Login View Demo opens home dashboard directly', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await tester.pumpWidget(const MaterialApp(home: LoginScreen(repository: MockAuthRepository())));
    await tester.pump(const Duration(milliseconds: 800));
    final demo = find.byKey(const ValueKey('oxro_demo_button'));
    expect(demo, findsOneWidget);
    await tester.ensureVisible(demo);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(demo);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.byType(HomeDashboardScreen), findsOneWidget);
    expect(find.byType(OxroPartnerOnboarding), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Existing verification entry opens new business step', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DocumentationVerificationScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Business & Owner Details'), findsOneWidget);
    expect(find.text('1/7'), findsOneWidget);
  });
}
