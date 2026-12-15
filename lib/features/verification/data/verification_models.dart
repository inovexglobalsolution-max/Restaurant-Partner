enum VerificationStatus {
  notSubmitted,
  pending,
  underReview,
  approved,
  rejected,
  resubmissionRequired,
}

extension VerificationStatusLabel on VerificationStatus {
  String get label {
    switch (this) {
      case VerificationStatus.notSubmitted:
        return 'Not Submitted';
      case VerificationStatus.pending:
        return 'Pending';
      case VerificationStatus.underReview:
        return 'Under Review';
      case VerificationStatus.approved:
        return 'Approved';
      case VerificationStatus.rejected:
        return 'Rejected';
      case VerificationStatus.resubmissionRequired:
        return 'Resubmission Required';
    }
  }

  String get description {
    switch (this) {
      case VerificationStatus.notSubmitted:
        return 'You have not submitted your restaurant documents yet.';
      case VerificationStatus.pending:
      case VerificationStatus.underReview:
        return 'Your documents are currently under review.';
      case VerificationStatus.approved:
        return 'Documentation Verified Successfully.';
      case VerificationStatus.rejected:
        return 'Your submission was rejected. See the reason below.';
      case VerificationStatus.resubmissionRequired:
        return 'Some documents need to be updated and resubmitted.';
    }
  }
}

VerificationStatus statusFromString(String? value) {
  return VerificationStatus.values.firstWhere(
    (s) => s.name == value,
    orElse: () => VerificationStatus.notSubmitted,
  );
}

class VerificationDocument {
  const VerificationDocument({
    required this.key,
    required this.fileName,
    required this.path,
    required this.sizeBytes,
    required this.mime,
  });

  final String key;
  final String fileName;
  final String path;
  final int sizeBytes;
  final String mime;

  Map<String, dynamic> toJson() => {
    'key': key,
    'fileName': fileName,
    'path': path,
    'sizeBytes': sizeBytes,
    'mime': mime,
  };

  factory VerificationDocument.fromJson(Map<String, dynamic> json) {
    return VerificationDocument(
      key: json['key'] as String? ?? '',
      fileName: json['fileName'] as String? ?? '',
      path: json['path'] as String? ?? '',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      mime: json['mime'] as String? ?? '',
    );
  }
}

class VerificationDraft {
  VerificationDraft({
    this.restaurantName = '',
    this.ifsc = '',
    this.restaurantAddress = '',
    this.email = '',
    this.contact = '',
    this.pincode = '',
    this.operatingSince = '',
    this.ownerName = '',
    this.ownerMobile = '',
    this.ownerEmail = '',
    this.identityType = 'Aadhaar Card',
    this.legalName = '',
    this.gstNumber = '',
    this.fssaiNumber = '',
    this.businessType = 'Proprietorship',
    this.panNumber = '',
    this.bankHolder = '',
    this.bankName = '',
    this.accountNumber = '',
    this.accountConfirm = '',
    this.bankIfsc = '',
    this.bankBranch = '',
    this.addrLine = '',
    this.building = '',
    this.area = '',
    this.city = '',
    this.district = '',
    this.state = 'Tamil Nadu',
    this.addrPin = '',
    this.addressProofType = 'Utility Bill',
    Map<String, VerificationDocument?>? documents,
    Map<String, dynamic>? setupDetails,
  }) : documents = documents ?? {}, setupDetails = setupDetails ?? {};

  String restaurantName;
  String ifsc;
  String restaurantAddress;
  String email;
  String contact;
  String pincode;
  String operatingSince;

  String ownerName;
  String ownerMobile;
  String ownerEmail;
  String identityType;

  String legalName;
  String gstNumber;
  String fssaiNumber;
  String businessType;
  String panNumber;

  String bankHolder;
  String bankName;
  String accountNumber;
  String accountConfirm;
  String bankIfsc;
  String bankBranch;

  String addrLine;
  String building;
  String area;
  String city;
  String district;
  String state;
  String addrPin;
  String addressProofType;

  final Map<String, VerificationDocument?> documents;
  final Map<String, dynamic> setupDetails;

  Map<String, dynamic> toJson() => {
    'restaurantName': restaurantName,
    'ifsc': ifsc,
    'restaurantAddress': restaurantAddress,
    'email': email,
    'contact': contact,
    'pincode': pincode,
    'operatingSince': operatingSince,
    'ownerName': ownerName,
    'ownerMobile': ownerMobile,
    'ownerEmail': ownerEmail,
    'identityType': identityType,
    'legalName': legalName,
    'gstNumber': gstNumber,
    'fssaiNumber': fssaiNumber,
    'businessType': businessType,
    'panNumber': panNumber,
    'bankHolder': bankHolder,
    'bankName': bankName,
    'accountNumber': accountNumber,
    'accountConfirm': accountConfirm,
    'bankIfsc': bankIfsc,
    'bankBranch': bankBranch,
    'addrLine': addrLine,
    'building': building,
    'area': area,
    'city': city,
    'district': district,
    'state': state,
    'addrPin': addrPin,
    'addressProofType': addressProofType,
    'documents': documents.map((k, v) => MapEntry(k, v?.toJson())),
    'setupDetails': setupDetails,
  };

  factory VerificationDraft.fromJson(Map<String, dynamic> json) {
    final docs = (json['documents'] as Map?) ?? {};
    final parsedDocs = <String, VerificationDocument?>{};
    for (final entry in docs.entries) {
      final value = entry.value;
      parsedDocs[entry.key as String] = value == null
          ? null
          : VerificationDocument.fromJson(
              Map<String, dynamic>.from(value as Map),
            );
    }
    String s(String key) => (json[key] as String?) ?? '';
    return VerificationDraft(
      restaurantName: s('restaurantName'),
      ifsc: s('ifsc'),
      restaurantAddress: s('restaurantAddress'),
      email: s('email'),
      contact: s('contact'),
      pincode: s('pincode'),
      operatingSince: s('operatingSince'),
      ownerName: s('ownerName'),
      ownerMobile: s('ownerMobile'),
      ownerEmail: s('ownerEmail'),
      identityType: s('identityType').isEmpty
          ? 'Aadhaar Card'
          : s('identityType'),
      legalName: s('legalName'),
      gstNumber: s('gstNumber'),
      fssaiNumber: s('fssaiNumber'),
      businessType: s('businessType').isEmpty
          ? 'Proprietorship'
          : s('businessType'),
      panNumber: s('panNumber'),
      bankHolder: s('bankHolder'),
      bankName: s('bankName'),
      accountNumber: s('accountNumber'),
      accountConfirm: s('accountConfirm'),
      bankIfsc: s('bankIfsc'),
      bankBranch: s('bankBranch'),
      addrLine: s('addrLine'),
      building: s('building'),
      area: s('area'),
      city: s('city'),
      district: s('district'),
      state: s('state').isEmpty ? 'Tamil Nadu' : s('state'),
      addrPin: s('addrPin'),
      addressProofType: s('addressProofType').isEmpty
          ? 'Utility Bill'
          : s('addressProofType'),
      documents: parsedDocs,
      setupDetails: Map<String, dynamic>.from(json['setupDetails'] as Map? ?? {}),
    );
  }
}

class VerificationSubmission {
  const VerificationSubmission({
    required this.draft,
    required this.submittedAt,
    required this.status,
    this.remarks,
  });

  final VerificationDraft draft;
  final DateTime submittedAt;
  final VerificationStatus status;
  final String? remarks;

  Map<String, dynamic> toJson() => {
    'draft': draft.toJson(),
    'submittedAt': submittedAt.toIso8601String(),
    'status': status.name,
    'remarks': remarks,
  };

  factory VerificationSubmission.fromJson(Map<String, dynamic> json) {
    return VerificationSubmission(
      draft: VerificationDraft.fromJson(
        Map<String, dynamic>.from(json['draft'] as Map? ?? {}),
      ),
      submittedAt:
          DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: statusFromString(json['status'] as String?),
      remarks: json['remarks'] as String?,
    );
  }
}
