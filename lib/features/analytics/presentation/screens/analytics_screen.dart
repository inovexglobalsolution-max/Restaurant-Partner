import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/analytics_repository.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, this.repository = const AnalyticsRepository()});

  final AnalyticsRepository repository;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  AnalyticsRange _range = AnalyticsRange.d7;
  AnalyticsData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await widget.repository.fetchAnalytics(_range);
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
    });
  }

  String _formatAmount(double value) {
    if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(2)}L';
    }
    final raw = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (int i = 0; i < raw.length; i++) {
      buffer.write(raw[i]);
      final remaining = raw.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write(',');
    }
    return '₹$buffer';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        backgroundColor: OxroColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        top: false,
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: OxroColors.orange),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildRangeChips(),
                    const SizedBox(height: 14),
                    _buildChartCard(),
                    const SizedBox(height: 14),
                    _buildStatCards(),
                    const SizedBox(height: 14),
                    _buildTopDishes(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildRangeChips() {
    const ranges = [
      (AnalyticsRange.d7, '7D'),
      (AnalyticsRange.d30, '30D'),
      (AnalyticsRange.m1, '1M'),
      (AnalyticsRange.m3, '3M'),
    ];
    return Row(
      children: [
        for (final (range, label) in ranges) ...[
          Expanded(
            child: InkWell(
              onTap: () {
                if (_range == range) return;
                setState(() => _range = range);
                _load();
              },
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _range == range ? OxroColors.orange : OxroColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _range == range ? OxroColors.orange : OxroColors.border,
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _range == range ? Colors.white : OxroColors.text,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          if ((range, label) != ranges.last) const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _buildChartCard() {
    final data = _data!;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: OxroColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Revenue Trend',
            style: TextStyle(
              color: OxroColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: CustomPaint(
              painter: _BarChartPainter(values: data.barValues),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final label in data.barLabels)
                Expanded(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: OxroColors.muted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCards() {
    final data = _data!;
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.receipt_long_rounded,
            label: 'Total Orders',
            value: '${data.totalOrders}',
            delta: '+${data.ordersDeltaPct.toStringAsFixed(0)}%',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.currency_rupee_rounded,
            label: 'Total Revenue',
            value: _formatAmount(data.totalRevenue),
            delta: '+${data.revenueDeltaPct.toStringAsFixed(0)}%',
          ),
        ),
      ],
    );
  }

  Widget _buildTopDishes() {
    final data = _data!;
    final maxOrders = data.topDishes.fold<int>(
      1,
      (max, dish) => dish.orders > max ? dish.orders : max,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: OxroColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Top Dishes',
            style: TextStyle(
              color: OxroColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          for (final dish in data.topDishes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: OxroColors.orange.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${dish.rank}',
                      style: const TextStyle(
                        color: OxroColors.orangeDeep,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dish.name.replaceAll('\n', ' '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: OxroColors.text,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: dish.orders / maxOrders,
                            minHeight: 5,
                            backgroundColor: OxroColors.border,
                            valueColor: const AlwaysStoppedAnimation(
                              OxroColors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${dish.orders} orders',
                    style: const TextStyle(
                      color: OxroColors.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.delta,
  });

  final IconData icon;
  final String label;
  final String value;
  final String delta;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: OxroColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: OxroColors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: OxroColors.orangeDeep),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F7E8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_upward_rounded,
                      size: 11,
                      color: OxroColors.green,
                    ),
                    Text(
                      delta.replaceFirst('+', ''),
                      style: const TextStyle(
                        color: OxroColors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(color: OxroColors.muted, fontSize: 11),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: OxroColors.navyDark,
              fontSize: 20,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({required this.values});

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    final peak = maxValue <= 0 ? 1.0 : maxValue;
    const gridLines = 3;

    final gridPaint = Paint()
      ..color = OxroColors.border
      ..strokeWidth = 1;
    for (int i = 1; i <= gridLines; i++) {
      final y = size.height * i / (gridLines + 1);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final slot = size.width / values.length;
    final barWidth = (slot * 0.52).clamp(14.0, 44.0);

    for (int i = 0; i < values.length; i++) {
      final ratio = values[i] / peak;
      final barHeight = (size.height - 4) * ratio;
      final left = slot * i + (slot - barWidth) / 2;
      final top = size.height - barHeight;
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(left, top, barWidth, barHeight),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      final isPeak = values[i] == peak;
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isPeak
              ? const [OxroColors.orangeBright, OxroColors.orangeDeep]
              : [
                  OxroColors.orange.withValues(alpha: 0.55),
                  OxroColors.orange.withValues(alpha: 0.85),
                ],
        ).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.values != values;
}
