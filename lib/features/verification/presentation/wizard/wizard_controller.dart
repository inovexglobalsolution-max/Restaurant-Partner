import 'package:flutter/material.dart';

import '../../data/verification_models.dart';
import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';

class ReviewSection {
  const ReviewSection({
    required this.title,
    required this.icon,
    required this.issues,
  });

  final String title;
  final IconData icon;
  final List<String> issues;

  bool get complete => issues.isEmpty;
}

class VerificationWizardController {
  VerificationWizardController({this.onChanged});

  final VoidCallback? onChanged;

  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]{2,}$');
  static final RegExp _phoneRegex = RegExp(r'^[6-9]\d{9}$');
  static final RegExp _ifscRegex = RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$');
  static final RegExp _gstinRegex = RegExp(
    r'^\d{2}[A-Z]{5}\d{4}[A-Z][1-9A-Z]Z[0-9A-Z]$',
  );
  static final RegExp _fssaiRegex = RegExp(r'^\d{14}$');
  static final RegExp _panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$');
  static final RegExp _pinRegex = RegExp(r'^\d{6}$');
  static final RegExp _accountRegex = RegExp(r'^\d{9,18}$');

  final restaurantName = TextEditingController();
  final ifsc = TextEditingController();
  final restaurantAddress = TextEditingController();
  final email = TextEditingController();
  final contact = TextEditingController();
  final pincode = TextEditingController();
  final since = TextEditingController();
  final ownerName = TextEditingController();
  final ownerMobile = TextEditingController();
  final ownerEmail = TextEditingController();
  final legalName = TextEditingController();
  final gstin = TextEditingController();
  final fssai = TextEditingController();
  final pan = TextEditingController();
  final bankHolder = TextEditingController();
  final bankName = TextEditingController();
  final account = TextEditingController();
  final accountConfirm = TextEditingController();
  final bankIfsc = TextEditingController();
  final bankBranch = TextEditingController();
  final addrLine = TextEditingController();
  final building = TextEditingController();
  final area = TextEditingController();
  final city = TextEditingController();
  final district = TextEditingController();
  final addrPin = TextEditingController();

  VerificationDraft draft = VerificationDraft();

  void fillFrom(VerificationDraft d) {
    draft = d;
    restaurantName.text = d.restaurantName;
    ifsc.text = d.ifsc;
    restaurantAddress.text = d.restaurantAddress;
    email.text = d.email;
    contact.text = d.contact;
    pincode.text = d.pincode;
    since.text = d.operatingSince;
    ownerName.text = d.ownerName;
    ownerMobile.text = d.ownerMobile;
    ownerEmail.text = d.ownerEmail;
    legalName.text = d.legalName;
    gstin.text = d.gstNumber;
    fssai.text = d.fssaiNumber;
    pan.text = d.panNumber;
    bankHolder.text = d.bankHolder;
    bankName.text = d.bankName;
    account.text = d.accountNumber;
    accountConfirm.text = d.accountConfirm;
    bankIfsc.text = d.bankIfsc;
    bankBranch.text = d.bankBranch;
    addrLine.text = d.addrLine;
    building.text = d.building;
    area.text = d.area;
    city.text = d.city;
    district.text = d.district;
    addrPin.text = d.addrPin;
  }

  VerificationDraft readDraft() {
    draft
      ..restaurantName = restaurantName.text.trim()
      ..ifsc = ifsc.text.trim().toUpperCase()
      ..restaurantAddress = restaurantAddress.text.trim()
      ..email = email.text.trim()
      ..contact = contact.text.trim()
      ..pincode = pincode.text.trim()
      ..operatingSince = since.text.trim()
      ..ownerName = ownerName.text.trim()
      ..ownerMobile = ownerMobile.text.trim()
      ..ownerEmail = ownerEmail.text.trim()
      ..legalName = legalName.text.trim()
      ..gstNumber = gstin.text.trim().toUpperCase()
      ..fssaiNumber = fssai.text.trim()
      ..panNumber = pan.text.trim().toUpperCase()
      ..bankHolder = bankHolder.text.trim()
      ..bankName = bankName.text.trim()
      ..accountNumber = account.text.trim()
      ..accountConfirm = accountConfirm.text.trim()
      ..bankIfsc = bankIfsc.text.trim().toUpperCase()
      ..bankBranch = bankBranch.text.trim()
      ..addrLine = addrLine.text.trim()
      ..building = building.text.trim()
      ..area = area.text.trim()
      ..city = city.text.trim()
      ..district = district.text.trim()
      ..addrPin = addrPin.text.trim();
    return draft;
  }

  String? required(String? value, String label) =>
      (value == null || value.trim().isEmpty) ? 'Enter $label' : null;

  String? vEmail(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Enter email';
    if (!_emailRegex.hasMatch(text)) return 'Enter a valid email';
    return null;
  }

  String? vPhone(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Enter mobile number';
    if (!_phoneRegex.hasMatch(text)) {
      return 'Enter a valid 10-digit Indian number';
    }
    return null;
  }

  String? vIfsc(String? v, {String label = 'IFSC'}) {
    final text = (v ?? '').trim().toUpperCase();
    if (text.isEmpty) return 'Enter $label';
    if (!_ifscRegex.hasMatch(text)) {
      return 'Enter a valid 11-character IFSC (e.g. SBIN0001234)';
    }
    return null;
  }

  String? vPin(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Enter PIN code';
    if (!_pinRegex.hasMatch(text)) return 'PIN must be 6 digits';
    return null;
  }

  String? vSince(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Enter year';
    final year = int.tryParse(text);
    final now = DateTime.now().year;
    if (year == null || year < 1900 || year > now) {
      return 'Enter a valid year (1900-$now)';
    }
    return null;
  }

  String? vGstin(String? v) {
    final text = (v ?? '').trim().toUpperCase();
    if (text.isEmpty) return 'Enter GST number';
    if (!_gstinRegex.hasMatch(text)) return 'Enter a valid 15-character GSTIN';
    return null;
  }

  String? vFssai(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Enter FSSAI license number';
    if (!_fssaiRegex.hasMatch(text)) return 'FSSAI license must be 14 digits';
    return null;
  }

  String? vPan(String? v) {
    final text = (v ?? '').trim().toUpperCase();
    if (text.isEmpty) return 'Enter PAN number';
    if (!_panRegex.hasMatch(text)) {
      return 'PAN must be 10 characters (e.g. ABCDE1234F)';
    }
    return null;
  }

  String? vAccount(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Enter account number';
    if (!_accountRegex.hasMatch(text)) {
      return 'Account number must be 9-18 digits';
    }
    return null;
  }

  String? vConfirm(String? v) {
    if ((v ?? '').trim().isEmpty) return 'Confirm your account number';
    if ((v ?? '').trim() != account.text.trim()) {
      return 'Account numbers do not match';
    }
    return null;
  }

  static const List<(String, String)> requiredDocuments = [
    ('restaurant_front', 'Restaurant Front View photo'),
    ('owner_photo', 'Owner photo'),
    ('identity_doc', 'Identity proof document'),
    ('gst_cert', 'GST certificate'),
    ('fssai_cert', 'FSSAI license certificate'),
    ('registration_cert', 'Business registration certificate'),
    ('pan_doc', 'PAN document'),
    ('bank_proof', 'Bank account proof (cancelled cheque)'),
    ('address_proof', 'Address proof document'),
  ];

  List<String> missingDocuments() {
    readDraft();
    return [
      for (final (key, label) in requiredDocuments)
        if (draft.documents[key] == null) label,
    ];
  }

  List<String> missingDocumentsFor(Set<String> keys) {
    readDraft();
    return [
      for (final (key, label) in requiredDocuments)
        if (keys.contains(key) && draft.documents[key] == null) label,
    ];
  }

  List<ReviewSection> reviewSummary() {
    final d = readDraft();
    final restaurant = <String>[
      if (d.restaurantName.isEmpty) 'Restaurant name',
      if (vIfsc(d.ifsc) != null) 'IFSC code',
      if (d.restaurantAddress.isEmpty) 'Restaurant address',
      if (vEmail(d.email) != null) 'Email ID',
      if (vPhone(d.contact) != null) 'Contact number',
      if (vPin(d.pincode) != null) 'PIN code',
      if (vSince(d.operatingSince) != null) 'Operating since year',
    ];
    final owner = <String>[
      if (d.ownerName.isEmpty) 'Owner name',
      if (vPhone(d.ownerMobile) != null) 'Owner mobile',
      if (vEmail(d.ownerEmail) != null) 'Owner email',
      if (d.documents['owner_photo'] == null) 'Owner photo',
      if (d.documents['identity_doc'] == null) 'Identity proof document',
    ];
    final photos = <String>[
      if (d.documents['restaurant_front'] == null)
        'Restaurant Front View photo',
    ];
    final legal = <String>[
      if (d.legalName.isEmpty) 'Legal business name',
      if (vGstin(d.gstNumber) != null) 'GST number',
      if (vFssai(d.fssaiNumber) != null) 'FSSAI license',
      if (vPan(d.panNumber) != null) 'PAN number',
      if (d.documents['gst_cert'] == null) 'GST certificate',
      if (d.documents['fssai_cert'] == null) 'FSSAI license certificate',
      if (d.documents['registration_cert'] == null)
        'Business registration certificate',
      if (d.documents['pan_doc'] == null) 'PAN document',
    ];
    final bank = <String>[
      if (d.bankHolder.isEmpty) 'Account holder name',
      if (d.bankName.isEmpty) 'Bank name',
      if (vAccount(d.accountNumber) != null) 'Account number',
      if (vConfirm(d.accountConfirm) != null) 'Confirm account number',
      if (vIfsc(d.bankIfsc) != null) 'Bank IFSC',
      if (d.bankBranch.isEmpty) 'Bank branch',
      if (d.documents['bank_proof'] == null) 'Cancelled cheque / bank proof',
    ];
    final address = <String>[
      if (d.addrLine.isEmpty) 'Complete address',
      if (d.building.isEmpty) 'Building / street',
      if (d.area.isEmpty) 'Area / locality',
      if (d.city.isEmpty) 'City',
      if (d.district.isEmpty) 'District',
      if (vPin(d.addrPin) != null) 'Address PIN code',
      if (d.documents['address_proof'] == null) 'Address proof document',
    ];
    return [
      ReviewSection(
        title: 'Restaurant Details',
        icon: Icons.storefront_outlined,
        issues: restaurant,
      ),
      ReviewSection(
        title: 'Owner Details',
        icon: Icons.person_outline_rounded,
        issues: owner,
      ),
      ReviewSection(
        title: 'Restaurant Business Photos',
        icon: Icons.photo_camera_outlined,
        issues: photos,
      ),
      ReviewSection(
        title: 'Legal Business Documents',
        icon: Icons.description_outlined,
        issues: legal,
      ),
      ReviewSection(
        title: 'Bank Account Verification',
        icon: Icons.account_balance_wallet_outlined,
        issues: bank,
      ),
      ReviewSection(
        title: 'Restaurant Address Verification',
        icon: Icons.home_work_outlined,
        issues: address,
      ),
    ];
  }

  List<String> allIssues() =>
      reviewSummary().expand((s) => s.issues).toList(growable: false);

  Widget upload(
    String label,
    String docKey, {
    bool required = true,
    bool imagesOnly = true,
    DocumentPicker? picker,
  }) {
    return DocumentUploadTile(
      label: label,
      docKey: docKey,
      required: required,
      imagesOnly: imagesOnly,
      document: draft.documents[docKey],
      onChanged: (doc) {
        draft.documents[docKey] = doc;
        onChanged?.call();
      },
      picker: picker,
    );
  }

  Widget dropdown({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    IconData? icon,
  }) {
    return InputDecorator(
      decoration: creamDecoration(
        hint: label,
        icon: icon ?? Icons.expand_more_rounded,
      ),
      isEmpty: false,
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFFF7F1E8),
          style: const TextStyle(
            color: Color(0xFF102A43),
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          icon: const Icon(Icons.expand_more_rounded, color: Color(0xFF9B8E7D)),
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  void dispose() {
    for (final c in [
      restaurantName,
      ifsc,
      restaurantAddress,
      email,
      contact,
      pincode,
      since,
      ownerName,
      ownerMobile,
      ownerEmail,
      legalName,
      gstin,
      fssai,
      pan,
      bankHolder,
      bankName,
      account,
      accountConfirm,
      bankIfsc,
      bankBranch,
      addrLine,
      building,
      area,
      city,
      district,
      addrPin,
    ]) {
      c.dispose();
    }
  }
}
