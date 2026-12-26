import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:restaurant_partner/app/theme/app_theme.dart';
import 'package:restaurant_partner/features/verification/data/verification_models.dart';
import 'package:restaurant_partner/features/verification/data/verification_repository.dart';
import 'package:restaurant_partner/features/verification/presentation/screens/documentation_status_screen.dart';
import 'package:restaurant_partner/features/verification/presentation/screens/documentation_verification_screen.dart';
import 'package:restaurant_partner/features/verification/presentation/widgets/document_upload_tile.dart';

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

class FakeDocumentPicker implements DocumentPicker {
  const FakeDocumentPicker();

  @override
  Future<VerificationDocument?> pick({
    required String key,
    required bool imagesOnly,
    ImageSource? source,
  }) async {
    return VerificationDocument(
      key: key,
      fileName: '$key.${imagesOnly ? 'jpg' : 'pdf'}',
      path:
          '${Directory.systemTemp.path}${Platform.pathSeparator}fake_$key.${imagesOnly ? 'jpg' : 'pdf'}',
      sizeBytes: 2048,
      mime: imagesOnly ? 'image/jpeg' : 'application/pdf',
    );
  }
}

Widget app(Widget home) {
  return MaterialApp(
    theme: OxroTheme.light(),
    home: home,
    debugShowCheckedModeBanner: false,
  );
}

Widget verificationScreen() => const DocumentationVerificationScreen(
  repository: LocalVerificationRepository(),
  picker: FakeDocumentPicker(),
);

Future<void> pumpScreen(WidgetTester tester) async {
  await tester.pumpWidget(app(verificationScreen()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

Future<void> enterField(WidgetTester tester, String key, String value) async {
  final finder = find.byKey(ValueKey('oxro_field_$key'));
  expect(finder, findsOneWidget, reason: 'field $key');
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.enterText(finder, value);
  await tester.pump();
}

Future<void> tapCta(WidgetTester tester, String label) async {
  final finder = find.byKey(ValueKey('oxro_cta_$label'));
  expect(finder, findsOneWidget, reason: 'cta $label');
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

Future<void> uploadDoc(WidgetTester tester, String kind) async {
  final finder = find.text('Upload $kind');
  expect(finder, findsOneWidget, reason: 'upload $kind');
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> fillBusinessFields(WidgetTester tester) async {
  await enterField(tester, 'restaurant', 'Royal Kitchens');
  await enterField(tester, 'owner', 'Ravi Sharma');
  await enterField(tester, 'phone', '9876543211');
  await enterField(tester, 'email', 'owner@royalkitchens.in');
  await enterField(tester, 'since', '2019');
}

Future<void> fillLocationFields(WidgetTester tester) async {
  await enterField(tester, 'shop', 'Advaita Ashram');
  await enterField(tester, 'street', '261A, Advaita Ashram Road');
  await enterField(tester, 'city', 'Salem');
  await enterField(tester, 'pin', '636301');
  await enterField(tester, 'area', 'Fairlands');
  await enterField(tester, 'district', 'Salem');
}

Future<void> fillLegalFields(WidgetTester tester) async {
  await enterField(tester, 'legalName', 'Royal Kitchens Pvt Ltd');
  await enterField(tester, 'fssai', '12421018001075');
  await enterField(tester, 'pan', 'AABCT1234F');
  await enterField(tester, 'gst', '33AABCT1234A1Z5');
}

Future<void> fillBankFields(WidgetTester tester) async {
  await enterField(tester, 'holder', 'Ravi Sharma');
  await enterField(tester, 'account', '123456789012');
  await enterField(tester, 'ifsc', 'SBIN0001234');
  await enterField(tester, 'bankName', 'State Bank of India');
  await enterField(tester, 'accountConfirm', '123456789012');
  await enterField(tester, 'bankBranch', 'Salem Main Branch');
}

/// Advances business -> location -> hours -> legal using field values only.
Future<void> advanceToLegal(WidgetTester tester) async {
  await fillBusinessFields(tester);
  await tapCta(tester, 'Save & Continue');
  expect(find.text('Location & Delivery Zone'), findsOneWidget);

  await fillLocationFields(tester);
  await tapCta(tester, 'Confirm Location');

  await tapCta(tester, 'Save Timings & Continue');
  expect(find.text('FSSAI, PAN & Tax Docs'), findsOneWidget);
}

/// Advances all the way to the bank step using field values only.
Future<void> advanceToBank(WidgetTester tester) async {
  await advanceToLegal(tester);
  await fillLegalFields(tester);
  await tapCta(tester, 'Verify & Continue');
  expect(find.text('Bank & Payouts'), findsOneWidget);
}

Future<void> tapTermsCheckbox(WidgetTester tester) async {
  final checkbox = find.byType(CheckboxListTile);
  expect(checkbox, findsOneWidget);
  await tester.ensureVisible(checkbox);
  await tester.pump();
  await tester.tap(checkbox);
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  for (final size in _sizes) {
    testWidgets(
      'Verification renders without overflow at ${size.width}x${size.height}',
      (tester) async {
        setViewSize(tester, size);
        SharedPreferences.setMockInitialValues({});
        await pumpScreen(tester);

        expect(find.text('Business & Owner Details'), findsOneWidget);
        expect(
          find.text('Brand identity, contact & restaurant category'),
          findsOneWidget,
        );
        expect(find.text('1/7'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('oxro_cta_Save & Continue')),
          findsOneWidget,
        );
        expect(find.text('Location & Delivery Zone'), findsNothing);
      },
    );
  }

  testWidgets('Empty business step blocks progression with errors', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await tapCta(tester, 'Save & Continue');

    expect(find.text('Business & Owner Details'), findsOneWidget);
    expect(find.text('Location & Delivery Zone'), findsNothing);
    expect(find.text('Required'), findsWidgets);
  });

  testWidgets('Invalid PAN and IFSC are rejected on legal and bank steps', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 2400));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await advanceToLegal(tester);

    await enterField(tester, 'pan', 'BADPAN');
    await tapCta(tester, 'Verify & Continue');
    expect(find.text('Enter valid PAN'), findsOneWidget);
    expect(find.text('FSSAI, PAN & Tax Docs'), findsOneWidget);

    await fillLegalFields(tester);
    await tapCta(tester, 'Verify & Continue');
    expect(find.text('Bank & Payouts'), findsOneWidget);

    await enterField(tester, 'ifsc', 'BADIFSC');
    await tapCta(tester, 'Save Bank & Continue');
    expect(find.text('Enter valid IFSC'), findsOneWidget);
    expect(find.text('Bank & Payouts'), findsOneWidget);
  });

  testWidgets('Account confirmation mismatch is rejected on the bank step', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 2400));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await advanceToBank(tester);

    await enterField(tester, 'holder', 'Ravi Sharma');
    await enterField(tester, 'account', '1234567890');
    await enterField(tester, 'ifsc', 'SBIN0001234');
    await enterField(tester, 'bankName', 'State Bank of India');
    await enterField(tester, 'accountConfirm', '1234567891');
    await enterField(tester, 'bankBranch', 'Salem Main Branch');

    await tapCta(tester, 'Save Bank & Continue');

    expect(find.text('Account numbers do not match'), findsOneWidget);
    expect(find.text('Bank & Payouts'), findsOneWidget);
  });

  testWidgets('Missing documents block submission at the terms step', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 2400));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await advanceToBank(tester);
    await fillBankFields(tester);
    await tapCta(tester, 'Save Bank & Continue');
    expect(find.text('Terms & Conditions'), findsOneWidget);

    await tapTermsCheckbox(tester);
    await tapCta(tester, 'Accept & Continue');

    expect(
      find.text('Please attach all required documents and photos.'),
      findsOneWidget,
    );
    expect(find.text('Terms & Conditions'), findsOneWidget);
  });

  testWidgets(
    'Completing all seven steps submits and lands on the review page',
    (tester) async {
      setViewSize(tester, const Size(360, 2400));
      SharedPreferences.setMockInitialValues({});
      await pumpScreen(tester);

      await fillBusinessFields(tester);
      await uploadDoc(tester, 'Owner Photo');
      await uploadDoc(tester, 'Identity Proof');
      await tapCta(tester, 'Save & Continue');

      await fillLocationFields(tester);
      await uploadDoc(tester, 'Address Proof');
      await tapCta(tester, 'Confirm Location');

      await tapCta(tester, 'Save Timings & Continue');

      await fillLegalFields(tester);
      await uploadDoc(tester, 'Registration Certificate');
      await uploadDoc(tester, 'FSSAI PDF');
      await uploadDoc(tester, 'PAN');
      await uploadDoc(tester, 'GST Certificate');
      await tapCta(tester, 'Verify & Continue');

      await fillBankFields(tester);
      await uploadDoc(tester, 'Cancelled Cheque');
      await tapCta(tester, 'Save Bank & Continue');

      await uploadDoc(tester, 'Kitchen');
      await uploadDoc(tester, 'Packing');
      await uploadDoc(tester, 'Facade');
      await tapTermsCheckbox(tester);
      await tapCta(tester, 'Accept & Continue');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.text('Application Under Review'), findsOneWidget);

      final repo = const LocalVerificationRepository();
      final submission = await repo.submission();
      expect(submission, isNotNull);
      expect(submission!.status, VerificationStatus.pending);
      expect(submission.draft.restaurantName, 'Royal Kitchens');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('verification_wizard_step'), isNull);
    },
  );

  testWidgets(
    'Save & Continue persists draft; reopening resumes at location step',
    (tester) async {
      setViewSize(tester, const Size(360, 2400));
      SharedPreferences.setMockInitialValues({});
      await pumpScreen(tester);

      await fillBusinessFields(tester);
      await tapCta(tester, 'Save & Continue');
      expect(find.text('Location & Delivery Zone'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('verification_draft'), contains('Royal Kitchens'));

      await tester.pumpWidget(app(verificationScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('Location & Delivery Zone'), findsOneWidget);
    },
  );

  testWidgets(
    'Save & Continue saves draft and back returns to business step',
    (tester) async {
      setViewSize(tester, const Size(360, 800));
      SharedPreferences.setMockInitialValues({});
      await pumpScreen(tester);

      await fillBusinessFields(tester);
      await tapCta(tester, 'Save & Continue');
      expect(find.text('Location & Delivery Zone'), findsOneWidget);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('verification_draft'), contains('Royal Kitchens'));

      await tester.tap(find.byIcon(Icons.arrow_back).first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();

      expect(find.text('Business & Owner Details'), findsOneWidget);
      final field = tester.widget<TextFormField>(
        find.byKey(const ValueKey('oxro_field_restaurant')),
      );
      expect(field.controller!.text, 'Royal Kitchens');
    },
  );

  testWidgets(
    'Status screen shows NOT_SUBMITTED with CTA when nothing stored',
    (tester) async {
      setViewSize(tester, const Size(360, 800));
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(app(const DocumentationStatusScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Not Submitted Yet'), findsOneWidget);
      expect(find.text('Start Documentation Verification'), findsOneWidget);
    },
  );
}
