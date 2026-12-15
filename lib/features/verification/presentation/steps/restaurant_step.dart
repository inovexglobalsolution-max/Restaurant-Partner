import 'package:flutter/material.dart';

import '../widgets/form_field.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class RestaurantStep extends StatelessWidget {
  const RestaurantStep({
    super.key,
    required this.wiz,
    required this.width,
    required this.formKey,
  });

  final VerificationWizardController wiz;
  final double width;
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const StepHeading(
            art: 'restaurant_storefront.png',
            title: 'Restaurant Details',
            subtitle: 'Tell us about your restaurant — this is what partners see as your business identity.',
          ),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.restaurantName,
              hint: 'Restaurant Name',
              icon: Icons.restaurant_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.restaurantName = v,
              validator: (v) => wiz.required(v, 'restaurant name'),
            ),
            right: creamField(
              controller: wiz.ifsc,
              hint: 'IFSC Code (11 chars)',
              icon: Icons.account_balance_outlined,
              capitalization: TextCapitalization.characters,
              maxLength: 11,
              onChanged: (v) => wiz.draft.ifsc = v.toUpperCase(),
              validator: (v) => wiz.vIfsc(v, label: 'IFSC code'),
            ),
          ),
          const SizedBox(height: 12),
          creamField(
            controller: wiz.restaurantAddress,
            hint: 'Restaurant Full Address',
            icon: Icons.location_on_outlined,
            maxLines: 2,
            capitalization: TextCapitalization.words,
            onChanged: (v) => wiz.draft.restaurantAddress = v,
            validator: (v) => wiz.required(v, 'restaurant address'),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.email,
              hint: 'Email ID',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) => wiz.draft.email = v,
              validator: wiz.vEmail,
            ),
            right: creamField(
              controller: wiz.contact,
              hint: 'Contact Number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              onChanged: (v) => wiz.draft.contact = v,
              validator: wiz.vPhone,
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.pincode,
              hint: 'Location / PIN Code',
              icon: Icons.pin_drop_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6,
              onChanged: (v) => wiz.draft.pincode = v,
              validator: wiz.vPin,
            ),
            right: creamField(
              controller: wiz.since,
              hint: 'Operating Since (Year)',
              icon: Icons.calendar_month_outlined,
              keyboardType: TextInputType.number,
              maxLength: 4,
              onChanged: (v) => wiz.draft.operatingSince = v,
              validator: wiz.vSince,
            ),
          ),
        ],
      ),
    );
  }
}
