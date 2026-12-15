import 'package:flutter/material.dart';

import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class LegalDocsStep extends StatelessWidget {
  const LegalDocsStep({
    super.key,
    required this.wiz,
    required this.width,
    required this.formKey,
    this.picker,
  });

  final VerificationWizardController wiz;
  final double width;
  final GlobalKey<FormState> formKey;
  final DocumentPicker? picker;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StepHeading(
            art: 'legal_verification.png',
            title: 'Legal Business Documents',
            subtitle: 'Upload your GST, FSSAI and registration proofs — these are mandatory.',
          ),
          creamField(
            controller: wiz.legalName,
            hint: 'Registered Legal Business Name',
            icon: Icons.gavel_outlined,
            capitalization: TextCapitalization.words,
            onChanged: (v) => wiz.draft.legalName = v,
            validator: (v) => wiz.required(v, 'legal name'),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.gstin,
              hint: 'GST Number (15 chars)',
              icon: Icons.receipt_long_outlined,
              capitalization: TextCapitalization.characters,
              maxLength: 15,
              onChanged: (v) => wiz.draft.gstNumber = v.toUpperCase(),
              validator: wiz.vGstin,
            ),
            right: creamField(
              controller: wiz.fssai,
              hint: 'FSSAI License Number (14 digits)',
              icon: Icons.verified_outlined,
              keyboardType: TextInputType.number,
              maxLength: 14,
              onChanged: (v) => wiz.draft.fssaiNumber = v,
              validator: wiz.vFssai,
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: wiz.upload(
              'GST Certificate (PDF, JPG, PNG)',
              'gst_cert',
              imagesOnly: false,
              picker: picker,
            ),
            right: wiz.upload(
              'FSSAI License Certificate (PDF, JPG, PNG)',
              'fssai_cert',
              imagesOnly: false,
              picker: picker,
            ),
          ),
          const SizedBox(height: 12),
          wiz.dropdown(
            label: 'Business Registration Type',
            value: wiz.draft.businessType,
            options: const [
              'Proprietorship',
              'Partnership Firm',
              'LLP',
              'Private Limited Company',
              'OPC',
              'Cooperative Society',
            ],
            onChanged: (v) => wiz.draft.businessType = v ?? 'Proprietorship',
            icon: Icons.business_center_outlined,
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: wiz.upload(
              'Registration Certificate (PDF, JPG, PNG)',
              'registration_cert',
              imagesOnly: false,
              picker: picker,
            ),
            right: creamField(
              controller: wiz.pan,
              hint: 'PAN Number (e.g. ABCDE1234F)',
              icon: Icons.credit_card_outlined,
              capitalization: TextCapitalization.characters,
              maxLength: 10,
              onChanged: (v) => wiz.draft.panNumber = v.toUpperCase(),
              validator: wiz.vPan,
            ),
          ),
          const SizedBox(height: 12),
          wiz.upload(
            'PAN Document (PDF, JPG, PNG)',
            'pan_doc',
            imagesOnly: false,
            picker: picker,
          ),
        ],
      ),
    );
  }
}
