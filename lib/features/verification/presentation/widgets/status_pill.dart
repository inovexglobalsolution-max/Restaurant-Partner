import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/verification_models.dart';

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData icon) = switch (status) {
      VerificationStatus.approved => (
        const Color(0x2216A34A),
        const Color(0xFF4ADE80),
        Icons.verified_rounded,
      ),
      VerificationStatus.pending || VerificationStatus.underReview => (
        const Color(0x22FF6A00),
        OxroColors.orangeLight,
        Icons.hourglass_top_rounded,
      ),
      VerificationStatus.rejected ||
      VerificationStatus.resubmissionRequired => (
        const Color(0x22E84A4A),
        const Color(0xFFFF8A6A),
        Icons.error_outline_rounded,
      ),
      VerificationStatus.notSubmitted => (
        const Color(0x1F8FA9CC),
        const Color(0xFFA9BDD6),
        Icons.cloud_upload_outlined,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 15),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}
