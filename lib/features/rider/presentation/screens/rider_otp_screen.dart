import 'package:flutter/material.dart';
import '../../data/rider_flow_data.dart';
import '../theme/oxro_theme.dart';
import '../widgets/oxro_widgets.dart';
import 'rider_handover_success_screen.dart';

class RiderOtpScreen extends StatefulWidget {
  const RiderOtpScreen({super.key, required this.data});
  final RiderFlowData data;

  @override
  State<RiderOtpScreen> createState() => _RiderOtpScreenState();
}

class _RiderOtpScreenState extends State<RiderOtpScreen> {
  String _otp = '';
  bool _showError = false;

  void _tapDigit(String digit) {
    if (_otp.length >= 4) return;
    setState(() {
      _showError = false;
      _otp += digit;
    });
  }

  void _backspace() {
    if (_otp.isEmpty) return;
    setState(() {
      _showError = false;
      _otp = _otp.substring(0, _otp.length - 1);
    });
  }

  void _clear() => setState(() {
        _otp = '';
        _showError = false;
      });

  void _verify() {
    if (_otp.length != 4 || _otp != RiderFlowData.riderOtp) {
      setState(() => _showError = true);
      showOxroMessage(context, 'Invalid OTP. Demo pickup code is ${RiderFlowData.riderOtp}.');
      return;
    }
    widget.data.handoverCompleted = true;
    widget.data.handoverCompletedAt = DateTime.now();
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RiderHandoverSuccessScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final keyLabels = <String>['1', '2', '3', '4', '5', '6', '7', '8', '9', 'Clear', '0', 'Backspace'];
    return Scaffold(
      body: Column(children: [
        const OxroHeader(
          title: 'Verify Pickup OTP',
          subtitle: 'Royal Kitchens • Order #OX-4928',
          progressStep: 2,
          trailing: Text('Step 2 of 3', style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 10.5, fontWeight: FontWeight.w800)),
        ),
        Expanded(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 22), child: Column(children: [
          OxroCard(
            borderColor: const Color(0xFFBBF7D0),
            child: Row(children: [
              ClipOval(child: Image.asset('assets/images/rider/rider_avatar.jpg', width: 46, height: 46, fit: BoxFit.cover)),
              const SizedBox(width: 10),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${RiderFlowData.riderName} • ${RiderFlowData.riderPlate}', style: TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w900, fontSize: 12.5)),
                Text('4 / 4 items sealed • Pickup Gate 2', style: TextStyle(color: OxroColors.muted, fontSize: 10.5)),
              ])),
              Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: OxroColors.success, borderRadius: BorderRadius.circular(20)), child: const Text('SEALED', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900))),
            ]),
          ),
          const SizedBox(height: 13),
          OxroCard(
            borderColor: OxroColors.blue.withValues(alpha: .4),
            child: Column(children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: const LinearGradient(colors: [OxroColors.navyDark, OxroColors.navy, OxroColors.blue]),
                ),
                child: Row(children: [
                  const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('SECURITY HANDSHAKE', style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 9.5, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    SizedBox(height: 6),
                    Text('Ask rider for 4-digit OTP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                    SizedBox(height: 4),
                    Text('Match the pickup code shown in the rider app.', style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 10.5)),
                    SizedBox(height: 4),
                    Text('Demo code: 4829', style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 10, fontWeight: FontWeight.w700)),
                  ])),
                  Image.asset('assets/images/rider/rider_handover.png', width: 85, height: 86, fit: BoxFit.contain),
                ]),
              ),
              const SizedBox(height: 17),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: List.generate(4, (index) {
                final value = index < _otp.length ? _otp[index] : '';
                return Container(
                  width: 54,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6FC),
                    border: Border.all(color: value.isNotEmpty ? OxroColors.blue : OxroColors.outline, width: value.isNotEmpty ? 2 : 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(value, style: const TextStyle(color: OxroColors.navy, fontSize: 23, fontWeight: FontWeight.w900)),
                );
              })),
              if (_showError) const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text('Incorrect OTP. Ask Arun Kumar for the correct pickup code.', textAlign: TextAlign.center, style: TextStyle(color: OxroColors.error, fontSize: 10.5, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: keyLabels.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 2.0),
                itemBuilder: (context, index) {
                  final label = keyLabels[index];
                  return OutlinedButton(
                    onPressed: label == 'Clear' ? _clear : label == 'Backspace' ? _backspace : () => _tapDigit(label),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: OxroColors.navy,
                      backgroundColor: label == 'Clear' || label == 'Backspace' ? const Color(0xFFEDEDFB) : const Color(0xFFF7F8FC),
                      side: BorderSide(color: OxroColors.outline.withValues(alpha: .65)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: label == 'Backspace'
                        ? const Icon(Icons.backspace_outlined, size: 18)
                        : Text(label, style: TextStyle(fontSize: label.length > 1 ? 11 : 17, fontWeight: FontWeight.w800)),
                  );
                },
              ),
              const SizedBox(height: 15),
              OxroPrimaryButton(label: 'Confirm Handover (#OX-4928)', icon: Icons.verified_outlined, onPressed: _verify),
            ]),
          ),
        ]))),
      ]),
      bottomNavigationBar: const OxroBottomNav(),
    );
  }
}
