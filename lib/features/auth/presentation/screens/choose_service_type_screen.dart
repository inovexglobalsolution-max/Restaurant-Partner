import 'package:flutter/material.dart';
import '../../../onboarding/oxro_partner_onboarding.dart';
class ChooseServiceTypeScreen extends StatelessWidget {
  const ChooseServiceTypeScreen({super.key});
  @override Widget build(BuildContext context)=>const OxroPartnerOnboarding(initialScreen:PartnerScreen.service);
}
