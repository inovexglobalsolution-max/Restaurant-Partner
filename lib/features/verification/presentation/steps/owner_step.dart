import 'package:flutter/material.dart';

import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class OwnerStep extends StatelessWidget {
  const OwnerStep({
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
            title: 'Owner Details',
            subtitle: 'Who owns this restaurant? We verify the owner along with the business.',
          ),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.ownerName,
              hint: 'Owner Full Name',
              icon: Icons.person_outline,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.ownerName = v,
              validator: (v) => wiz.required(v, 'owner name'),
            ),
            right: wiz.dropdown(
              label: 'Identity Proof Type',
              value: wiz.draft.identityType,
              options: const [
                'Aadhaar Card',
                'PAN Card',
                'Voter ID',
                'Driving Licence',
                'Passport',
              ],
              onChanged: (v) => wiz.draft.identityType = v ?? 'Aadhaar Card',
              icon: Icons.badge_outlined,
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.ownerMobile,
              hint: 'Owner Mobile Number',
              icon: Icons.smartphone_outlined,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              onChanged: (v) => wiz.draft.ownerMobile = v,
              validator: wiz.vPhone,
            ),
            right: creamField(
              controller: wiz.ownerEmail,
              hint: 'Owner Email ID',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => wiz.draft.ownerEmail = v,
              validator: wiz.vEmail,
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: wiz.upload(
              'Owner Photo (JPG, PNG · max 5MB)',
              'owner_photo',
              picker: picker,
            ),
            right: wiz.upload(
              'Identity Document (PDF, JPG, PNG · max 5MB)',
              'identity_doc',
              imagesOnly: false,
              picker: picker,
            ),
          ),
        ],
      ),
    );
  }
}
