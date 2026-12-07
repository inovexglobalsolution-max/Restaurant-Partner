import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/config/demo_config.dart';
import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../dashboard/presentation/screens/home_dashboard_screen.dart';
import '../../data/auth_repository.dart';
import '../../data/mock_auth_repository.dart';
import '../../data/real_auth_repository.dart';
import 'otp_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, AuthRepository? repository})
    : _repository =
          repository ??
          (kDemoAuth ? const MockAuthRepository() : const RealAuthRepository());

  final AuthRepository _repository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static final RegExp _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]{2,}$');

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _loading = false;
  bool _emailValid = false;

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onEmailChanged);
  }

  void _onEmailChanged() {
    final valid = _emailRegex.hasMatch(_emailController.text.trim());
    if (valid != _emailValid) setState(() => _emailValid = valid);
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter your email';
    if (!_emailRegex.hasMatch(text)) return 'Enter a valid email';
    return null;
  }

  Future<void> _login() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate() || _loading) return;
    final email = _emailController.text.trim();
    setState(() => _loading = true);
    try {
      await widget._repository.sendLoginOtp(email: email);
      if (!mounted) return;
      pushScreen(
        context,
        OtpScreen(
          email: email,
          mode: OtpMode.login,
          repository: widget._repository,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Unable to log in. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _google() async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final session = await widget._repository.signInWithGoogle();
      await SessionService.saveSession(
        token: session.token,
        partner: session.partner,
      );
      if (!mounted) return;
      replaceAllWith(context, const HomeDashboardScreen());
    } on GoogleSignupRequiredException catch (e) {
      if (!mounted) return;
      pushScreen(
        context,
        SignupScreen(
          repository: widget._repository,
          prefillName: e.name,
          prefillEmail: e.email,
        ),
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Google Sign-In failed. Please try again.');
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
    final logoSize = (size.height * 0.10).clamp(64.0, 88.0);
    final titleSize = (size.height * 0.036).clamp(26.0, 32.0);
    final canSubmit = _emailValid && !_loading;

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
                    children: [
                      Row(
                        children: [
                          Ink(
                            decoration: BoxDecoration(
                              color: const Color(0x1FFFFFFF),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0x2EFFFFFF),
                              ),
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
                        ],
                      ),
                      SizedBox(height: (size.height * 0.028).clamp(12.0, 36.0)),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: logoSize * 1.5,
                            height: logoSize * 1.5,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(40),
                              gradient: const RadialGradient(
                                colors: [Color(0x33FF6A00), Colors.transparent],
                              ),
                            ),
                          ),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              logoSize * 0.28,
                            ),
                            child: Image.asset(
                              'assets/images/logo.jpeg',
                              height: logoSize,
                              width: logoSize,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: (size.height * 0.024).clamp(10.0, 26.0)),
                      Text(
                        'Welcome Back!',
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: titleSize,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Login to manage your restaurant',
                        style: TextStyle(
                          color: Color(0xFFA9BDD6),
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: (size.height * 0.032).clamp(14.0, 34.0)),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _login(),
                        style: const TextStyle(
                          color: Color(0xFF102A43),
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Email Address',
                          hintStyle: const TextStyle(
                            color: Color(0xFF9B8E7D),
                            fontSize: 15,
                          ),
                          prefixIcon: const Icon(
                            Icons.alternate_email_rounded,
                            color: Color(0xFF9B8E7D),
                            size: 21,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF7F1E8),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 17,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: OxroColors.orange,
                              width: 2,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE84A4A),
                              width: 1.6,
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(
                              color: Color(0xFFE84A4A),
                              width: 1.8,
                            ),
                          ),
                          errorStyle: const TextStyle(
                            color: Color(0xFFFF8A6A),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _loading
                              ? null
                              : () => pushScreen(
                                  context,
                                  SignupScreen(repository: widget._repository),
                                ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 6,
                            ),
                            foregroundColor: const Color(0xFFFF5A3C),
                          ),
                          child: const Text(
                            'Create a new account?',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: (size.height * 0.012).clamp(6.0, 18.0)),
                      SizedBox(
                        width: double.infinity,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: canSubmit
                                ? OxroColors.orangeGradient
                                : null,
                            color: canSubmit ? null : const Color(0x33FF6A00),
                            boxShadow: canSubmit
                                ? const [
                                    BoxShadow(
                                      color: Color(0x66FF6A00),
                                      blurRadius: 22,
                                      offset: Offset(0, 8),
                                    ),
                                  ]
                                : null,
                          ),
                          child: FilledButton(
                            onPressed: canSubmit ? _login : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              disabledBackgroundColor: Colors.transparent,
                              disabledForegroundColor: const Color(0x99FFFFFF),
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
                                    'Login',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(height: (size.height * 0.026).clamp(14.0, 28.0)),
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(color: Color(0x33FFFFFF), height: 1),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'O R',
                              style: TextStyle(
                                color: Color(0xFF8FA9CC),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 4,
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(color: Color(0x33FFFFFF), height: 1),
                          ),
                        ],
                      ),
                      SizedBox(height: (size.height * 0.022).clamp(12.0, 22.0)),
                      SizedBox(
                        width: double.infinity,
                        child: _GoogleButton(
                          onPressed: _loading ? null : _google,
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

class _GoogleButton extends StatelessWidget {
  const _GoogleButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFFE8DCC9),
        minimumSize: const Size.fromHeight(56),
        side: const BorderSide(color: Color(0x3DFFFFFF), width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: const Color(0x0FFFFFFF),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _GoogleGPainter()),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Continue with Google',
              maxLines: 1,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.16
      ..strokeCap = StrokeCap.round;

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 6,
      math.pi * 0.72,
      false,
      paint,
    );
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.5,
      math.pi * 0.35,
      false,
      paint,
    );
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.85,
      math.pi * 0.35,
      false,
      paint,
    );
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 1.2,
      math.pi * 0.45,
      false,
      paint,
    );

    final barPaint = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - size.width * 0.085,
        radius * 0.95,
        size.width * 0.17,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(_GoogleGPainter oldDelegate) => false;
}
