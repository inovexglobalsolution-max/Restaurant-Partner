import 'package:flutter/material.dart';

import '../widgets/document_upload_tile.dart';
import '../widgets/form_field.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class PhotosStep extends StatelessWidget {
  const PhotosStep({
    super.key,
    required this.wiz,
    required this.width,
    this.picker,
  });

  final VerificationWizardController wiz;
  final double width;
  final DocumentPicker? picker;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
            art: 'menu_cloche.png',
          title: 'Restaurant Business Photos',
          subtitle: 'Photos help customers and our team verify your outlet. Only the front view is mandatory.',
        ),
        const Text('Example photos (illustrations only)', style: TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Row(children: [for (final file in ['kitchen_prep.jpg', 'packing_counter.jpg']) Expanded(child: Padding(padding: const EdgeInsets.all(3), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset('assets/onboarding/$file', height: 82, fit: BoxFit.cover))))]),
        const SizedBox(height: 12),
        twoCol(
          width: width,
          left: wiz.upload(
            'Restaurant Front View (mandatory)',
            'restaurant_front',
            picker: picker,
          ),
          right: wiz.upload(
            'Restaurant Logo',
            'restaurant_logo',
            required: false,
            picker: picker,
          ),
        ),
        const SizedBox(height: 12),
        twoCol(
          width: width,
          left: wiz.upload(
            'Interior Photo',
            'interior_photo',
            required: false,
            picker: picker,
          ),
          right: wiz.upload(
            'Kitchen Photo',
            'kitchen_photo',
            required: false,
            picker: picker,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 15,
              color: Color(0xFF8FA9CC),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'JPG or PNG, max 5 MB each. Tap any slot to choose between camera and gallery.',
                style: TextStyle(
                  color: Color(0xFF8FA9CC),
                  fontSize: 11,
                  height: 1.45,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
