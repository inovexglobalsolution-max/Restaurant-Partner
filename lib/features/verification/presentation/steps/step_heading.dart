import 'package:flutter/material.dart';

class StepHeading extends StatelessWidget {
  const StepHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.art,
  });

  final String title;
  final String subtitle;
  final String? art;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (art != null) ...[
            Center(child: Image.asset('assets/onboarding/$art', width: 86, height: 86, fit: BoxFit.contain)),
            const SizedBox(height: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFFA9BDD6),
              fontSize: 12,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
