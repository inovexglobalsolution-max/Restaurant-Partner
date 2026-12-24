import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../menu/presentation/screens/menu_screen.dart';
import '../../../profile/presentation/screens/settings_subpages.dart';
import '../../../dashboard/data/dashboard_repository.dart';
import '../../../../app/api/partner_api.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});
  @override
  Widget build(BuildContext context) => const ManageMenuScreen();
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});
  @override
  Widget build(BuildContext context) => const PartnerHelpScreen();
}

class SystemStatusScreen extends StatefulWidget {
  const SystemStatusScreen({super.key});
  @override
  State<SystemStatusScreen> createState() => _SystemStatusScreenState();
}

class _SystemStatusScreenState extends State<SystemStatusScreen> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic>? _data;
  DateTime? _checkedAt;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await PartnerApi.get('/health', requireAuth: false);
      if (!mounted) return;
      setState(() {
        _data = res.body;
        _checkedAt = DateTime.now();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = (_data?['status'] ?? '').toString();
    final service = (_data?['service'] ?? 'oxro-backend').toString();
    final db = _data?['db'] is Map ? Map<String, dynamic>.from(_data!['db'] as Map) : null;
    final dbEnabled = db?['enabled'] == true;
    final ok = status == 'ok';
    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(backgroundColor: OxroColors.navyDark, foregroundColor: Colors.white, title: const Text('System Status', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), elevation: 0,
        actions: [IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh))]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, size: 48, color: OxroColors.muted), const SizedBox(height: 12), Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: OxroColors.muted)), const SizedBox(height: 12), FilledButton(onPressed: _load, child: const Text('Retry'))])))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [Icon(ok ? Icons.check_circle : Icons.error, color: ok ? const Color(0xFF16A34A) : Colors.red, size: 32), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(ok ? 'Service Online' : 'Service Issue', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: OxroColors.text)), Text('Status: $status', style: const TextStyle(color: OxroColors.muted))]))]))),
                  const SizedBox(height: 12),
                  _row('Service', service),
                  _row('Database', dbEnabled ? 'Enabled' : 'Not enabled'),
                  _row('Last checked', _checkedAt == null ? '-' : _checkedAt!.toLocal().toString().substring(0, 19)),
                ]),
    );
  }

  Widget _row(String label, String value) => Card(child: ListTile(title: Text(label, style: const TextStyle(color: OxroColors.muted, fontSize: 13)), trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w700, color: OxroColors.text))));
}

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});
  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  final _repo = const DashboardRepository();
  bool _loading = true;
  String? _error;
  int _orders = 0;
  double _revenue = 0;
  double _revenueDelta = 0;
  List<Map<String, dynamic>> _payouts = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        _repo.fetchStats(),
        PartnerApi.get('/partner/v1/payouts'),
      ]);
      final stats = results[0] as dynamic;
      final payoutsRes = results[1] as dynamic;
      final list = (payoutsRes.body['payouts'] as List? ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      if (!mounted) return;
      setState(() {
        _orders = stats.totalOrders;
        _revenue = stats.totalRevenue;
        _revenueDelta = stats.revenueDeltaPct;
        _payouts = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  String _money(double v) {
    final s = v >= 100000 ? '${(v / 100000).toStringAsFixed(2)}L' : v >= 1000 ? '${(v / 1000).toStringAsFixed(1)}k' : v.toStringAsFixed(0);
    return '₹$s';
  }

  String _moneyPaise(dynamic p) {
    final n = (p is num) ? p.toInt() : int.tryParse('$p') ?? 0;
    return _money(n / 100.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(backgroundColor: OxroColors.navyDark, foregroundColor: Colors.white, title: const Text('Earnings', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)), elevation: 0,
        actions: [IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh))]),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, size: 48, color: OxroColors.muted), const SizedBox(height: 12), Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: OxroColors.muted)), const SizedBox(height: 12), FilledButton(onPressed: _load, child: const Text('Retry'))])))
              : ListView(padding: const EdgeInsets.all(16), children: [
                  Card(color: const Color(0xFF06163D), child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Total Revenue', style: TextStyle(color: Colors.white70, fontSize: 13)), const SizedBox(height: 6), Text(_money(_revenue), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)), const SizedBox(height: 6), Text('${_revenueDelta >= 0 ? '+' : ''}${_revenueDelta.toStringAsFixed(1)}% vs previous period', style: const TextStyle(color: Color(0xFFFFB703), fontSize: 12, fontWeight: FontWeight.w600))]))),
                  const SizedBox(height: 12),
                  Card(child: ListTile(leading: const Icon(Icons.receipt_long, color: OxroColors.orange), title: const Text('Total Orders'), trailing: Text('$_orders', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: OxroColors.text)))),
                  const SizedBox(height: 16),
                  const Text('Payout History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: OxroColors.text)),
                  const SizedBox(height: 8),
                  if (_payouts.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('No payouts yet.', style: TextStyle(color: OxroColors.muted))))
                  else
                    ..._payouts.map((p) => Card(child: ListTile(
                          leading: const Icon(Icons.account_balance_wallet, color: OxroColors.green),
                          title: Text(_moneyPaise(p['amountPaise']), style: const TextStyle(fontWeight: FontWeight.w800)),
                          subtitle: Text('${p['settledAt'] ?? ''}${(p['utr'] ?? '').toString().isNotEmpty ? ' · UTR ${p['utr']}' : ''}', style: const TextStyle(color: OxroColors.muted, fontSize: 12)),
                          trailing: Text('${p['status'] ?? 'settled'}', style: const TextStyle(fontWeight: FontWeight.w700, color: OxroColors.text)),
                        ))),
                ]),
    );
  }
}
