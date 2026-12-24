import 'package:flutter/material.dart';
import '../../../onboarding/oxro_partner_onboarding.dart';
import '../../data/auth_repository.dart';
enum OtpMode { login, signup }
class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key,required this.email,required this.mode,required this.repository});
  final String email;
  final OtpMode mode;
  final AuthRepository repository;
  @override Widget build(BuildContext context)=>OxroPartnerOnboarding(initialScreen:PartnerScreen.verifyEmail,repository:repository,initialEmail:email,initialLoginOtp:mode==OtpMode.login);
}
