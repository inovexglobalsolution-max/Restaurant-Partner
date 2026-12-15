import 'package:flutter/material.dart';

import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class BankStep extends StatelessWidget {
  const BankStep({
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
            art: 'bank_payout.png',
            title: 'Bank Account Verification',
            subtitle: 'Settlements are paid to this account. Details stay masked and secure.',
          ),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.bankHolder,
              hint: 'Account Holder Name',
              icon: Icons.person_outline,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.bankHolder = v,
              validator: (v) => wiz.required(v, 'account holder name'),
            ),
            right: creamField(
              controller: wiz.bankName,
              hint: 'Bank Name',
              icon: Icons.account_balance_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.bankName = v,
              validator: (v) => wiz.required(v, 'bank name'),
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.account,
              hint: 'Account Number',
              icon: Icons.numbers_outlined,
              keyboardType: TextInputType.number,
              maxLength: 18,
              onChanged: (v) => wiz.draft.accountNumber = v,
              validator: wiz.vAccount,
            ),
            right: creamField(
              controller: wiz.accountConfirm,
              hint: 'Confirm Account Number',
              icon: Icons.lock_outline,
              keyboardType: TextInputType.number,
              maxLength: 18,
              onChanged: (v) => wiz.draft.accountConfirm = v,
              validator: wiz.vConfirm,
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.bankIfsc,
              hint: 'IFSC Code (11 chars)',
              icon: Icons.code_outlined,
              capitalization: TextCapitalization.characters,
              maxLength: 11,
              onChanged: (v) => wiz.draft.bankIfsc = v.toUpperCase(),
              validator: (v) => wiz.vIfsc(v),
            ),
            right: creamField(
              controller: wiz.bankBranch,
              hint: 'Bank Branch Name',
              icon: Icons.location_city_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.bankBranch = v,
              validator: (v) => wiz.required(v, 'branch name'),
            ),
          ),
          const SizedBox(height: 12),
          wiz.upload(
            'Cancelled Cheque / Bank Proof (PDF, JPG, PNG)',
            'bank_proof',
            imagesOnly: false,
            picker: picker,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x1A16A34A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x3316A34A)),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: Color(0xFF4ADE80),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bank details are stored securely and only the last 4 digits of your account are shown after submission.',
                    style: TextStyle(
                      color: Color(0xFFA9E5BE),
                      fontSize: 11,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
