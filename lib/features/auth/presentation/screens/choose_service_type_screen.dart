import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../verification/presentation/screens/documentation_verification_screen.dart';

class ChooseServiceTypeScreen extends StatefulWidget {
  const ChooseServiceTypeScreen({super.key});

  @override
  State<ChooseServiceTypeScreen> createState() =>
      _ChooseServiceTypeScreenState();
}

class _ChooseServiceTypeScreenState extends State<ChooseServiceTypeScreen> {
  String? _saving;

  static const _options = [
    _ServiceOption(
      value: 'both',
      title: 'Both food delivery & dining',
      description: 'List your restaurant on both the delivery and dining sections.',
      icons: [Icons.delivery_dining_rounded, Icons.restaurant_rounded],
      tint: Color(0xFFFFE3D3),
      iconColor: OxroColors.orangeDeep,
    ),
    _ServiceOption(
      value: 'delivery_only',
      title: 'Food delivery only',
      description: 'List your restaurant in the delivery section only.',
      icons: [Icons.two_wheeler_rounded],
      tint: Color(0xFFFFE9D6),
      iconColor: Color(0xFFDB7C38),
    ),
    _ServiceOption(
      value: 'dining_only',
      title: 'Dining only',
      description: 'List your restaurant in the dining section only.',
      icons: [Icons.restaurant_rounded],
      tint: Color(0xFFF3E8FF),
      iconColor: Color(0xFF7C3AED),
    ),
  ];

  Future<void> _register(_ServiceOption option) async {
    if (_saving != null) return;
    setState(() => _saving = option.value);
    await SessionService.saveServiceType(option.value);
    if (!mounted) return;
    replaceAllWith(context, const DocumentationVerificationScreen());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      gradient: OxroColors.orangeGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.restaurant_rounded,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'OXRO Partner',
                    style: TextStyle(
                      color: OxroColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Select the service you want to register for',
                        style: TextStyle(
                          color: OxroColors.text,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'You can update this later with our support team.',
                        style: TextStyle(
                          color: OxroColors.muted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final option in _options) ...[
                        _ServiceCard(
                          option: option,
                          busy: _saving == option.value,
                          enabled: _saving == null,
                          onRegister: () => _register(option),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceOption {
  const _ServiceOption({
    required this.value,
    required this.title,
    required this.description,
    required this.icons,
    required this.tint,
    required this.iconColor,
  });

  final String value;
  final String title;
  final String description;
  final List<IconData> icons;
  final Color tint;
  final Color iconColor;
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.option,
    required this.busy,
    required this.enabled,
    required this.onRegister,
  });

  final _ServiceOption option;
  final bool busy;
  final bool enabled;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      elevation: 2,
      shadowColor: const Color(0x1F102A43),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: enabled ? onRegister : null,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: OxroColors.border),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.title,
                      style: const TextStyle(
                        color: OxroColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      option.description,
                      style: const TextStyle(
                        color: OxroColors.muted,
                        fontSize: 12,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: OxroColors.orange,
                            ),
                          )
                        : TextButton(
                            key: ValueKey('register_${option.value}'),
                            onPressed: enabled ? onRegister : null,
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 32),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: OxroColors.orangeDark,
                            ),
                            child: const Text(
                              'Register now',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 4,
                child: Container(
                  height: 96,
                  decoration: BoxDecoration(
                    color: option.tint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < option.icons.length; i++)
                        Icon(
                          option.icons[i],
                          size: i == 0 ? 44 : 34,
                          color: option.iconColor,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
