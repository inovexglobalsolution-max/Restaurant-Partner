import 'package:flutter/material.dart';
import '../../../onboarding/oxro_partner_onboarding.dart';
import '../../data/auth_repository.dart';
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.repository});
  final AuthRepository? repository;
  @override Widget build(BuildContext context)=>OxroPartnerOnboarding(initialScreen:PartnerScreen.login,repository:repository);
}
