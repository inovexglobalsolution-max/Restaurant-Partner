import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/router/oxro_page_route.dart';
import '../../../../app/session/session_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../dashboard/presentation/screens/home_dashboard_screen.dart';
import '../../../verification/data/verification_models.dart';
import '../../../verification/data/verification_repository.dart';
import '../../../verification/presentation/screens/documentation_status_screen.dart';
import '../../../verification/presentation/screens/documentation_verification_screen.dart';
import '../../data/auth_repository.dart';
import 'choose_service_type_screen.dart';

enum OtpMode { login, signup }

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.email,
    required this.mode,
    required this.repository,
  });

  final String email;
  final OtpMode mode;
  final AuthRepository repository;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _resendSeconds = 30;

  final List<TextEditingController> _boxes = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _nodes = List.generate(6, (_) => FocusNode());

  int _resendIn = _resendSeconds;
  Timer? _timer;
  bool _loading = false;
  bool _otpError = false;
  String? _errorText;

  String get _otp => _boxes.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendIn = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendIn <= 1) {
        timer.cancel();
        if (mounted) setState(() => _resendIn = 0);
      } else {
        if (mounted) setState(() => _resendIn -= 1);
      }
    });
  }

  Future<void> _resend() async {
    if (_resendIn > 0 || _loading) return;
    setState(() {
      _loading = true;
      _errorText = null;
      _otpError = false;
    });
    try {
      await widget.repository.sendLoginOtp(email: widget.email);
      if (!mounted) return;
      _startResendTimer();
      _showMessage('OTP sent to ${widget.email}');
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } catch (_) {
      if (!mounted) return;
      _showError('Could not resend OTP. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verify() async {
    if (_otp.length != 6 || _loading) {
      setState(() {
        _otpError = true;
        _errorText = 'Enter the 6-digit code';
      });
      return;
    }
    setState(() {
      _loading = true;
      _otpError = false;
      _errorText = null;
    });
    try {
      if (widget.mode == OtpMode.login) {
        final session = await widget.repository.verifyLoginOtp(
          email: widget.email,
          otp: _otp,
        );
        await SessionService.saveSession(
          token: session.token,
          partner: session.partner,
        );
        if (!mounted) return;
        final submission = await const LocalVerificationRepository()
            .submission();
        if (!mounted) return;
        final serviceType = await SessionService.serviceType();
        if (!mounted) return;
        if (serviceType != null) {
          if (submission != null &&
              submission.status == VerificationStatus.approved) {
            replaceAllWith(context, const HomeDashboardScreen());
          } else if (submission == null) {
            replaceAllWith(context, const DocumentationVerificationScreen());
          } else {
            replaceAllWith(
              context,
              DocumentationStatusScreen(submission: submission),
            );
          }
        } else {
          replaceAllWith(context, const ChooseServiceTypeScreen());
        }
      } else {
        await widget.repository.verifySignupOtp(email: widget.email, otp: _otp);
        if (!mounted) return;
        final serviceType = await SessionService.serviceType();
        if (!mounted) return;
        replaceAllWith(
          context,
          serviceType != null
              ? const DocumentationVerificationScreen()
              : const ChooseServiceTypeScreen(),
        );
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _otpError = true;
        _errorText = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _otpError = true;
        _errorText = 'Verification failed. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onChanged(String value, int index) {
    if (_otpError) {
      setState(() {
        _otpError = false;
        _errorText = null;
      });
    }
    if (value.isNotEmpty && index < _nodes.length - 1) {
      _nodes[index + 1].requestFocus();
    }
    if (_otp.length == 6) _verify();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final controller in _boxes) {
      controller.dispose();
    }
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLogin = widget.mode == OtpMode.login;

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
                    SizedBox(height: (size.height * 0.03).clamp(12.0, 34.0)),
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0x1FFF6A00),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0x40FF6A00)),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        size: 34,
                        color: OxroColors.orangeLight,
                      ),
                    ),
                    SizedBox(height: (size.height * 0.024).clamp(12.0, 24.0)),
                    const Text(
                      'Verify your email',
                      maxLines: 1,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isLogin
                          ? 'Enter the 6-digit code we sent to'
                          : 'Almost done! Enter the 6-digit code we sent to',
                      style: const TextStyle(
                        color: Color(0xFFA9BDD6),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x1FFFFFFF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE8DCC9),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(height: (size.height * 0.028).clamp(16.0, 32.0)),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (index) {
                        return SizedBox(
                          width: 47,
                          height: 56,
                          child: TextField(
                            controller: _boxes[index],
                            focusNode: _nodes[index],
                            keyboardType: TextInputType.number,
                            textInputAction: index < 5
                                ? TextInputAction.next
                                : TextInputAction.done,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFF7F1E8),
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              filled: true,
                              fillColor: const Color(0xFF132748),
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _otpError
                                      ? const Color(0xFFE84A4A)
                                      : const Color(0x1FFFFFFF),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _otpError
                                      ? const Color(0xFFE84A4A)
                                      : const Color(0x1FFFFFFF),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: OxroColors.orange,
                                  width: 2,
                                ),
                              ),
                            ),
                            onChanged: (value) => _onChanged(value, index),
                          ),
                        );
                      }),
                    ),
                    if (_errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        _errorText!,
                        style: const TextStyle(
                          color: Color(0xFFFF8A6A),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    SizedBox(height: (size.height * 0.024).clamp(14.0, 26.0)),
                    Center(
                      child: _resendIn > 0
                          ? Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(
                                    text: 'Resend code in ',
                                    style: TextStyle(
                                      color: Color(0xFFA9BDD6),
                                      fontSize: 13,
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        '0:${_resendIn.toString().padLeft(2, '0')}',
                                    style: const TextStyle(
                                      color: Color(0xFFE8DCC9),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : TextButton(
                              onPressed: _resend,
                              child: const Text(
                                'Resend code',
                                style: TextStyle(
                                  color: OxroColors.orangeLight,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                    ),
                    SizedBox(height: (size.height * 0.014).clamp(8.0, 18.0)),
                    SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: _otp.length == 6
                              ? OxroColors.orangeGradient
                              : null,
                          color: _otp.length == 6
                              ? null
                              : const Color(0x33FF6A00),
                          boxShadow: _otp.length == 6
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
                          onPressed: (_otp.length == 6 && !_loading)
                              ? _verify
                              : null,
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
                              : Text(
                                  isLogin
                                      ? 'Verify & Login'
                                      : 'Verify & Continue',
                                  style: const TextStyle(
                                    fontSize: 16,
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
    );
  }
}
