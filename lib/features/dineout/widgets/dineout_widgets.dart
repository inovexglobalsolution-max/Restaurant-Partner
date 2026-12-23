import 'package:flutter/material.dart';


import '../theme/oxro_dineout_theme.dart';




class PartnerScaffold extends StatelessWidget {
  const PartnerScaffold({super.key, required this.title, this.subtitle, required this.body, this.actions = const [], this.selectedTab = 0, this.showBottomNav = true, this.floatingActionButton});
  final String title;
  final String? subtitle;
  final Widget body;
  final List<Widget> actions;
  final int selectedTab;
  final bool showBottomNav;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroDineoutTheme.background,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(76),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [OxroDineoutTheme.navy, OxroDineoutTheme.navyMid, OxroDineoutTheme.blue], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
            boxShadow: [BoxShadow(color: Color(0x220A2463), blurRadius: 14, offset: Offset(0, 5))],
          ),
          child: SafeArea(child: Row(children: [
            if (Navigator.of(context).canPop()) IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.arrow_back, color: Colors.white)),
            if (!Navigator.of(context).canPop()) const SizedBox(width: 16),
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
              if (subtitle != null) Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFBFDBFE), fontSize: 11.5, fontWeight: FontWeight.w500)),
            ])),
            ...actions,
            const SizedBox(width: 12),
          ])),
        ),
      ),
      body: SafeArea(top: false, child: body),
      
      floatingActionButton: floatingActionButton,
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.margin});
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets? margin;
  @override
  Widget build(BuildContext context) => Container(margin: margin, padding: padding, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: OxroDineoutTheme.border), boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))]), child: child);
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: OxroDineoutTheme.navyMid))), ?trailing]);
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, this.kind = 'blue'});
  final String text;
  final String kind;
  @override
  Widget build(BuildContext context) {
    final Color color = switch (kind) {'green' => OxroDineoutTheme.green, 'red' => OxroDineoutTheme.red, 'amber' => const Color(0xFF9A6700), 'grey' => OxroDineoutTheme.muted, _ => OxroDineoutTheme.blue};
    return Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: color.withValues(alpha: .08), border: Border.all(color: color.withValues(alpha: .24)), borderRadius: BorderRadius.circular(30)), child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w800)));
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.note});
  final String label; final String value; final String? note;
  @override
  Widget build(BuildContext context) => Expanded(child: SectionCard(padding: const EdgeInsets.all(11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: OxroDineoutTheme.muted, fontSize: 10.5, fontWeight: FontWeight.w700)), const SizedBox(height: 8), FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: const TextStyle(color: OxroDineoutTheme.navyMid, fontSize: 19, fontWeight: FontWeight.w900))), if (note != null) Text(note!, style: const TextStyle(color: OxroDineoutTheme.green, fontSize: 10, fontWeight: FontWeight.w700))])));
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({super.key, required this.label, required this.onPressed, this.icon});
  final String label; final VoidCallback? onPressed; final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: onPressed, icon: Icon(icon ?? Icons.check_circle_outline, size: 18), label: Text(label)));
}

String inr(num value) => '\u20B9${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',')}';
void showAppMessage(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
