import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../wizard/wizard_controller.dart';
import 'step_heading.dart';

class ReviewStep extends StatelessWidget {
  const ReviewStep({
    super.key,
    required this.wiz,
    required this.onEditStep,
  });

  final VerificationWizardController wiz;
  final ValueChanged<int> onEditStep;

  @override
  Widget build(BuildContext context) {
    final sections = wiz.reviewSummary();
    final allComplete = sections.every((s) => s.complete);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StepHeading(
            art: 'restaurant_storefront.png',
          title: 'Review & Submit',
          subtitle: 'Double-check every section. You can jump back to fix anything before submitting.',
        ),
        for (var i = 0; i < sections.length; i++) ...[
          _ReviewCard(
            section: sections[i],
            onEdit: () => onEditStep(i),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: allComplete ? const Color(0x1A16A34A) : const Color(0x1FFF6A00),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: allComplete ? const Color(0x4D4ADE80) : const Color(0x40FF6A00),
            ),
          ),
          child: Row(
            children: [
              Icon(
                allComplete ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                color: allComplete ? const Color(0xFF4ADE80) : OxroColors.orangeLight,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  allComplete
                      ? 'Everything looks good. Submit when you are ready.'
                      : 'Some mandatory information is missing. Complete the highlighted sections before submitting.',
                  style: const TextStyle(
                    color: Color(0xFFE8DCC9),
                    fontSize: 11.5,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.section, required this.onEdit});

  final ReviewSection section;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final complete = section.complete;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF10294C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: complete ? const Color(0x2616A34A) : const Color(0x40FF6A00),
        ),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: complete ? const Color(0x1A16A34A) : const Color(0x1FFF6A00),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              section.icon,
              color: complete ? const Color(0xFF4ADE80) : OxroColors.orangeLight,
              size: 19,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        section.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(
                      complete ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                      size: 17,
                      color: complete ? const Color(0xFF4ADE80) : const Color(0xFFFF8A6A),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  complete ? 'Complete' : 'Missing: ${section.issues.join(', ')}',
                  maxLines: complete ? 1 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: complete ? const Color(0xFF8FE3B0) : const Color(0xFFFFB199),
                    fontSize: 10.5,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          TextButton(
            onPressed: onEdit,
            style: TextButton.styleFrom(
              foregroundColor: OxroColors.orangeLight,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
            ),
            child: const Text(
              'Edit',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
