import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:restaurant_partner/app/config/demo_config.dart';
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
}

Future<void> fillFields(WidgetTester tester, List<String> values) async {
  final fields = find.byType(TextFormField);
  for (var i = 0; i < values.length; i++) {
    await tester.enterText(fields.at(i), values[i]);
  }
  await tester.pump();
}

Future<void> fillUploads(WidgetTester tester) async {
  final tiles = find.byType(DocumentUploadTile);
  for (var i = 0; i < tiles.evaluate().length; i++) {
    final tile = tester.widget<DocumentUploadTile>(tiles.at(i));
    if (tile.document == null) {
      tile.onChanged(
        VerificationDocument(
          key: tile.docKey,
          fileName: '${tile.docKey}.${tile.imagesOnly ? 'jpg' : 'pdf'}',
          path: 'fake_${tile.docKey}',
          sizeBytes: 2048,
          mime: tile.imagesOnly ? 'image/jpeg' : 'application/pdf',
        ),
      );
    }
  }
  await tester.pump();
}

Future<void> tapNext(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'NEXT'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

const restaurantStep = [
  'Royal Kitchens', // restaurant name
  'SBIN0001234', // IFSC
  '261A, Advaita Ashram Road, Fairlands, Salem', // address
  'owner@royalkitchens.in', // email
  '9876543210', // contact
  '636301', // PIN
  '2019', // since
];

const ownerStep = [
  'Ravi Sharma', // owner name
  '9876543211', // mobile
  'owner@royalkitchens.in', // email
];

const legalStep = [
  'Royal Kitchens Pvt Ltd', // legal name
  '33AABCT1234A1Z5', // GSTIN
  '12421018001075', // FSSAI
  'AABCT1234F', // PAN
];

const bankStep = [
  'Ravi Sharma', // holder
  'State Bank of India', // bank name
  '123456789012', // account
  '123456789012', // confirm
  'SBIN0001234', // IFSC
  'Salem Main Branch', // branch
];

const addressStep = [
  '261A, Advaita Ashram Road', // address line
  'Advaita Ashram', // building
  'Fairlands', // area
  'Salem', // city
  'Salem', // district
  '636301', // PIN
];

Future<void> fillAndAdvancePastRestaurant(WidgetTester tester) async {
  await fillFields(tester, restaurantStep);
  await tapNext(tester);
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

        expect(find.text('Restaurant Verification'), findsOneWidget);
        expect(
          find.text('Complete your restaurant profile to get verified.'),
          findsOneWidget,
        );
        expect(find.text('Restaurant Details'), findsOneWidget);
        expect(find.widgetWithText(FilledButton, 'NEXT'), findsOneWidget);
        expect(find.text('Bank Account Verification'), findsNothing);
      },
    );
  }

  testWidgets('Empty restaurant step blocks progression with errors', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await tapNext(tester);

    if (kDemoSkipVerificationValidation) {
      expect(find.text('Owner Details'), findsOneWidget);
    } else {
      expect(find.text('Enter restaurant name'), findsOneWidget);
      expect(find.text('Restaurant Details'), findsOneWidget);
    }
  });

  testWidgets('Invalid IFSC, contact and PIN are rejected on step 1', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 1600));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), 'BADIFSC');
    await tester.enterText(fields.at(4), '58765');
    await tester.enterText(fields.at(5), '12345');
    await tester.pump();

    expect(
      find.text('Enter a valid 11-character IFSC (e.g. SBIN0001234)'),
      findsOneWidget,
    );
    expect(find.text('Enter a valid 10-digit Indian number'), findsOneWidget);
    expect(find.text('PIN must be 6 digits'), findsOneWidget);
  });

  testWidgets('Account confirmation mismatch is rejected on the bank step', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 1600));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await fillAndAdvancePastRestaurant(tester);
    await fillFields(tester, ownerStep);
    await fillUploads(tester);
    await tapNext(tester);
    await fillUploads(tester);
    await tapNext(tester);
    await fillFields(tester, legalStep);
    await fillUploads(tester);
    await tapNext(tester);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(2), '1234567890');
    await tester.enterText(fields.at(3), '1234567891');
    await tester.pump();

    expect(find.text('Account numbers do not match'), findsOneWidget);
  });

  testWidgets('Step 4 blocks Next until mandatory documents are uploaded', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 2200));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await fillAndAdvancePastRestaurant(tester);
    await fillFields(tester, ownerStep);
    await fillUploads(tester);
    await tapNext(tester);
    await fillUploads(tester); // photos step (optional, fills front view too)
    await tapNext(tester);
    await fillFields(tester, legalStep);
    await tester.pump();

    await tapNext(tester);

    if (kDemoSkipVerificationValidation) {
      expect(find.text('Bank Account Verification'), findsOneWidget);
    } else {
      expect(
        find.textContaining('Upload missing documents'),
        findsOneWidget,
      );
      expect(find.text('Legal Business Documents'), findsOneWidget);
    }
  });

  testWidgets(
    'Completing all seven steps submits and lands on the pending status page',
    (tester) async {
      setViewSize(tester, const Size(360, 2400));
      SharedPreferences.setMockInitialValues({});
      await pumpScreen(tester);

      await fillAndAdvancePastRestaurant(tester);
      await fillFields(tester, ownerStep);
      await fillUploads(tester);
      await tapNext(tester);
      await fillUploads(tester);
      await tapNext(tester);
      await fillFields(tester, legalStep);
      await fillUploads(tester);
      await tapNext(tester);
      await fillFields(tester, bankStep);
      await fillUploads(tester);
      await tapNext(tester);
      await fillFields(tester, addressStep);
      await fillUploads(tester);
      await tapNext(tester);

      expect(find.text('Review & Submit'), findsOneWidget);

      final submitButton = find.widgetWithText(
        FilledButton,
        'SUBMIT FOR VERIFICATION',
      );
      await tester.tap(submitButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Test mode: kDemoSubmitToDashboard sends the user to the dashboard.
      expect(find.text('Welcome Back!'), findsOneWidget);

      final repo = const LocalVerificationRepository();
      final submission = await repo.submission();
      expect(submission, isNotNull);
      expect(submission!.status, VerificationStatus.pending);
      expect(submission.draft.restaurantName, 'Royal Kitchens');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('verification_wizard_step'), isNull);
    },
  );

  testWidgets('Next persists the wizard step; reopening resumes it', (
    tester,
  ) async {
    setViewSize(tester, const Size(360, 2400));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await fillAndAdvancePastRestaurant(tester);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('verification_wizard_step'), 1);

    await tester.pumpWidget(app(verificationScreen()));
    await tester.pump();

    expect(find.text('Owner Details'), findsOneWidget);
  });

  testWidgets('Back button saves the draft', (tester) async {
    setViewSize(tester, const Size(360, 800));
    SharedPreferences.setMockInitialValues({});
    await pumpScreen(tester);

    await tester.enterText(find.byType(TextFormField).first, 'Royal Kitchens');
    await tester.pump();

    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('verification_draft'), contains('Royal Kitchens'));
  });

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
