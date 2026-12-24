import 'package:flutter/material.dart';
import '../../../onboarding/oxro_partner_onboarding.dart';
import '../../data/auth_repository.dart';
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key, required this.repository,this.prefillName,this.prefillEmail});
  final AuthRepository repository;
  final String? prefillName,prefillEmail;
  @override Widget build(BuildContext context)=>OxroPartnerOnboarding(initialScreen:PartnerScreen.createAccount,repository:repository,initialEmail:prefillEmail,initialName:prefillName);
}
