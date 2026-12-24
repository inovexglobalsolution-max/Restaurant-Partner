import 'package:flutter/material.dart';

import '../navigation.dart';
import '../theme.dart';

class PartnerHubScreen extends StatelessWidget {
  const PartnerHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      _HubItem('Manage Menu', 'Update dishes, prices and stock', Icons.restaurant_menu, '/menu', '6 dishes'),
      _HubItem('Analytics', 'Track sales and restaurant performance', Icons.insights, '/analytics', '₹48,250 revenue'),
      _HubItem('Manage Offers', 'Create and monitor campaigns', Icons.local_offer_outlined, '/offers', '5 campaigns'),
      _HubItem('Orders', 'Manage new, preparing and past orders', Icons.shopping_bag_outlined, '/orders', '5 active tickets'),
    ];
    return Scaffold(
      backgroundColor: OxroColors.background,
      body: SafeArea(
        child: Column(children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            decoration: BoxDecoration(gradient: oxroGradient, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.restaurant, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('OXRO Partner', style: oxroHeadline(size: 19, color: Colors.white)),
                  Text('Royal Kitchens', style: oxroBody(size: 12, color: const Color(0xFFBAE6FD))),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withValues(alpha: .2), borderRadius: BorderRadius.circular(30), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .4))), child: Text('Live', style: oxroHeadline(size: 10, color: OxroColors.cyanPale))),
              ]),
              const SizedBox(height: 24),
              Text('Partner Dashboard', style: oxroHeadline(size: 23, color: Colors.white)),
              const SizedBox(height: 4),
              Text('Choose a section to manage your restaurant.', style: oxroBody(size: 12, color: const Color(0xFFBFDBFE))),
            ]),
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: pages.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: .98),
                itemBuilder: (context, index) {
                  final item = pages[index];
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.pushNamed(context, item.route),
                    child: OxroCard(
                      radius: 16,
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: OxroColors.blueBright, size: 23)),
                        const Spacer(),
                        Text(item.title, style: oxroHeadline(size: 14)),
                        const SizedBox(height: 4),
                        Text(item.subtitle, style: oxroBody(size: 10.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 9),
                        Row(children: [Text(item.meta, style: oxroHeadline(size: 10, color: OxroColors.blueBright)), const Spacer(), const Icon(Icons.arrow_forward, size: 16, color: OxroColors.blueBright)]),
                      ]),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),
              OxroCard(
                child: Row(children: [
                  const Icon(Icons.account_balance_wallet_outlined, color: OxroColors.blueBright, size: 22),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Next Payout', style: oxroHeadline(size: 12)), Text('₹14,620 scheduled on Mon', style: oxroBody(size: 11))])),
                  const Icon(Icons.chevron_right, color: OxroColors.muted),
                ]),
              ),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: OxroBottomNav(current: 'home', onTap: (v) => goPartnerDestination(context, v)),
    );
  }
}

class _HubItem {
  const _HubItem(this.title, this.subtitle, this.icon, this.route, this.meta);
  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final String meta;
}
