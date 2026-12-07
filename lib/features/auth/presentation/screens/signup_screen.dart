import 'package:flutter/material.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/auth_repository.dart';
import 'otp_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    required this.repository,
    this.prefillName,
    this.prefillEmail,
  });

  final AuthRepository repository;
  final String? prefillName;
  final String? prefillEmail;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]{2,}$');
  static final RegExp _phoneRegex = RegExp(r'^[6-9]\d{9}$');

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _restaurantController;
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.prefillName ?? '');
    _emailController = TextEditingController(text: widget.prefillEmail ?? '');
    _restaurantController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _restaurantController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  InputDecoration _decoration({required String hint, required IconData icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9B8E7D), fontSize: 15),
      prefixIcon: Icon(icon, color: const Color(0xFF9B8E7D), size: 21),
      filled: true,
      fillColor: const Color(0xFFF7F1E8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.orange, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE84A4A), width: 1.6),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE84A4A), width: 1.8),
      ),
      errorStyle: const TextStyle(
        color: Color(0xFFFF8A6A),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String? _requireText(String value, String label) {
    if (value.trim().isEmpty) return 'Enter $label';
    return null;
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _loading) return;
    final email = _emailController.text.trim();
    setState(() => _loading = true);
    try {
      await widget.repository.register(
        name: _nameController.text.trim(),
        email: email,
        restaurantName: _restaurantController.text.trim(),
        phone: _phoneController.text.trim(),
        city: _cityController.text.trim(),
      );
      if (!mounted) return;
      pushScreen(
        context,
        OtpScreen(
          email: email,
          mode: OtpMode.signup,
          repository: widget.repository,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Registration failed. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: const Color(0xFF051D47),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A2650), Color(0xFF051D47), Color(0xFF030F25)],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 560,
                minHeight: size.height - MediaQuery.paddingOf(context).vertical,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Ink(
                        decoration: BoxDecoration(
                          color: const Color(0x1FFFFFFF),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0x2EFFFFFF)),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            size: 17,
                            color: Color(0xFFE8DCC9),
                          ),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      ),
                      SizedBox(height: (size.height * 0.02).clamp(8.0, 22.0)),
                      const Text(
                        'Create Your Account',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Tell us about yourself and your restaurant',
                        style: TextStyle(
                          color: Color(0xFFA9BDD6),
                          fontSize: 13.5,
                        ),
                      ),
                      SizedBox(height: (size.height * 0.024).clamp(12.0, 26.0)),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(
                          color: Color(0xFF102A43),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _decoration(
                          hint: 'Full Name',
                          icon: Icons.person_outline_rounded,
                        ),
                        validator: (v) => _requireText(v ?? '', 'your name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(
                          color: Color(0xFF102A43),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _decoration(
                          hint: 'Email Address',
                          icon: Icons.alternate_email_rounded,
                        ),
                        validator: (v) {
                          final text = (v ?? '').trim();
                          if (text.isEmpty) return 'Enter your email';
                          if (!_emailRegex.hasMatch(text)) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _restaurantController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(
                          color: Color(0xFF102A43),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _decoration(
                          hint: 'Restaurant Name',
                          icon: Icons.storefront_outlined,
                        ),
                        validator: (v) =>
                            _requireText(v ?? '', 'your restaurant name'),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(
                          color: Color(0xFF102A43),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _decoration(
                          hint: 'Phone Number (10 digits)',
                          icon: Icons.phone_outlined,
                        ),
                        validator: (v) {
                          final text = (v ?? '').trim();
                          if (text.isEmpty) return 'Enter your phone number';
                          if (!_phoneRegex.hasMatch(text)) {
                            return 'Enter a valid 10-digit phone number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _cityController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        style: const TextStyle(
                          color: Color(0xFF102A43),
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: _decoration(
                          hint: 'City',
                          icon: Icons.location_city_outlined,
                        ),
                        validator: (v) => _requireText(v ?? '', 'your city'),
                      ),
                      SizedBox(height: (size.height * 0.022).clamp(12.0, 24.0)),
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: OxroColors.orangeGradient,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x66FF6A00),
                                blurRadius: 22,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: FilledButton(
                            onPressed: _loading ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
