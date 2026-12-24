import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

typedef UploadSlot =
    Widget Function(
      String label,
      String docKey,
      bool required,
      bool imagesOnly,
    );

typedef FieldChanged = void Function(String value);

class VerificationHeader extends StatelessWidget {
  const VerificationHeader({super.key, required this.onBack, this.stepLabel});

  final VoidCallback onBack;
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B2545),
            Color(0xFF10294C),
            Color(0xFF1A3A5F),
          ],
          stops: [0.0, 0.62, 1.0],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
        border: Border(
          bottom: BorderSide(color: Color(0x33FF8A3D), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -46,
            top: -46,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x2EFF8A3D), Color(0x00FF8A3D)],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 18, 18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Ink(
                    decoration: BoxDecoration(
                      color: const Color(0x1AFFFFFF),
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x14FFFFFF)),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                      onPressed: onBack,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [OxroColors.orangeLight, OxroColors.orangeDeep],
                      ),
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x66FF6A00),
                          blurRadius: 16,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Restaurant Verification',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Complete your restaurant profile to get verified.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFFC7D4E8),
                            fontSize: 10.5,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (stepLabel != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x26FF8A3D),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: const Color(0x59FF8A3D)),
                            ),
                            child: Text(
                              stepLabel!,
                              style: const TextStyle(
                                color: OxroColors.orangeLight,
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration creamDecoration({
  required String hint,
  IconData? icon,
  bool filled = true,
  Color? fillColor,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: Color(0xFF9B8E7D), fontSize: 13.5),
    prefixIcon: icon == null
        ? null
        : Icon(icon, color: const Color(0xFF9B8E7D), size: 19),
    filled: filled,
    fillColor: fillColor ?? const Color(0xFFF7F1E8),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: OxroColors.orange, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE84A4A), width: 1.6),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE84A4A), width: 1.8),
    ),
    errorStyle: const TextStyle(
      color: Color(0xFFFF8A6A),
      fontWeight: FontWeight.w600,
      fontSize: 11.5,
    ),
  );
}

Widget creamField({
  required TextEditingController controller,
  required String hint,
  IconData? icon,
  String? Function(String?)? validator,
  TextInputType? keyboardType,
  TextCapitalization capitalization = TextCapitalization.none,
  TextInputAction? textInputAction,
  int? maxLength,
  int? maxLines,
  ValueChanged<String>? onChanged,
}) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textCapitalization: capitalization,
    textInputAction: textInputAction,
    maxLength: maxLength,
    maxLines: maxLines,
    onChanged: onChanged,
    style: const TextStyle(
      color: Color(0xFF102A43),
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
    ),
    decoration: creamDecoration(hint: hint, icon: icon),
    validator: validator,
  );
}

Widget twoCol({
  required double width,
  required Widget left,
  required Widget right,
}) {
  if (width < 480) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [left, const SizedBox(height: 12), right],
    );
  }
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: left),
      const SizedBox(width: 12),
      Expanded(child: right),
    ],
  );
}
