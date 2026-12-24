import 'package:flutter/material.dart';

import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class AddressStep extends StatelessWidget {
  const AddressStep({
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
            art: 'map_pin.png',
            title: 'Restaurant Address Verification',
            subtitle: 'Your legal operating address. It must match your address proof document.',
          ),
          const Text('Illustrative delivery map — not your live location', style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset('assets/onboarding/delivery_map.png', height: 120, fit: BoxFit.contain)),
          const SizedBox(height: 12),
          creamField(
            controller: wiz.addrLine,
            hint: 'Complete Address (Door No, Street)',
            icon: Icons.location_on_outlined,
            capitalization: TextCapitalization.words,
            maxLines: 2,
            onChanged: (v) => wiz.draft.addrLine = v,
            validator: (v) => wiz.required(v, 'address'),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.building,
              hint: 'Building / Street',
              icon: Icons.apartment_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.building = v,
              validator: (v) => wiz.required(v, 'building'),
            ),
            right: creamField(
              controller: wiz.area,
              hint: 'Area / Locality',
              icon: Icons.map_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.area = v,
              validator: (v) => wiz.required(v, 'area'),
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: creamField(
              controller: wiz.city,
              hint: 'City',
              icon: Icons.location_city_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.city = v,
              validator: (v) => wiz.required(v, 'city'),
            ),
            right: creamField(
              controller: wiz.district,
              hint: 'District',
              icon: Icons.map_outlined,
              capitalization: TextCapitalization.words,
              onChanged: (v) => wiz.draft.district = v,
              validator: (v) => wiz.required(v, 'district'),
            ),
          ),
          const SizedBox(height: 12),
          twoCol(
            width: width,
            left: wiz.dropdown(
              label: 'State',
              value: wiz.draft.state,
              options: const [
                'Tamil Nadu',
                'Karnataka',
                'Kerala',
                'Telangana',
                'Andhra Pradesh',
                'Maharashtra',
                'Delhi',
                'Gujarat',
                'Rajasthan',
                'West Bengal',
                'Other',
              ],
              onChanged: (v) => wiz.draft.state = v ?? 'Tamil Nadu',
              icon: Icons.public_outlined,
            ),
            right: creamField(
              controller: wiz.addrPin,
              hint: 'PIN Code',
              icon: Icons.pin_drop_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6,
              onChanged: (v) => wiz.draft.addrPin = v,
              validator: wiz.vPin,
            ),
          ),
          const SizedBox(height: 12),
          wiz.dropdown(
            label: 'Address Proof Type',
            value: wiz.draft.addressProofType,
            options: const [
              'Utility Bill',
              'Rental Agreement',
              'Property Document',
              'Trade Licence',
              'Other Business Address Proof',
            ],
            onChanged: (v) =>
                wiz.draft.addressProofType = v ?? 'Utility Bill',
            icon: Icons.description_outlined,
          ),
          const SizedBox(height: 12),
          wiz.upload(
            'Address Proof Document (PDF, JPG, PNG · max 5MB)',
            'address_proof',
            imagesOnly: false,
            picker: picker,
          ),
        ],
      ),
    );
  }
}
