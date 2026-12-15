import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:restaurant_partner/features/auth/data/mock_auth_repository.dart';
import 'package:restaurant_partner/features/auth/presentation/screens/login_screen.dart';
import 'package:restaurant_partner/features/onboarding/oxro_partner_onboarding.dart';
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
    final send = find.byKey(const ValueKey('oxro_cta_Send Login OTP'));
    await tester.ensureVisible(send);
    await tester.tap(send);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(find.text('Verify your email'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('Existing verification entry opens new business step', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DocumentationVerificationScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Business & Owner Details'), findsOneWidget);
    expect(find.text('1/6'), findsOneWidget);
  });
}
