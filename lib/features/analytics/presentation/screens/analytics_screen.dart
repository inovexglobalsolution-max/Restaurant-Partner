import 'package:flutter/material.dart';

import '../../data/analytics_data.dart';
import '../../services/export_service.dart';
import '../widgets/oxro_widgets.dart';
import '../widgets/partner_bottom_nav.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _period = 'week';
  String _metric = 'sales';
  int _selectedPoint = 5;
  int _selectedHour = 6;

  AnalyticsPeriodData get _data => analyticsPeriods[_period]!;

  void _setPeriod(String value) {
    setState(() {
      _period = value;
      _selectedPoint = _data.points.lastIndexWhere((point) => point.active);
      if (_selectedPoint < 0) _selectedPoint = _data.points.length - 1;
    });
  }

  Future<void> _export(String format, {String? range}) async {
    final label = range ?? (_period == 'today' ? 'Today' : _period == 'week' ? 'Dec 12 - 18' : 'Last 30 Days');
    try {
      final savedPath = format == 'PDF'
          ? await ExportService.saveAnalyticsPdf(rangeLabel: label, data: _data, dishes: topDishes, metric: _metric)
          : await ExportService.saveAnalyticsCsv(rangeLabel: label, data: _data, dishes: topDishes);
      if (mounted) showOxroMessage(context, savedPath == null ? 'Save cancelled.' : '$format report saved successfully.');
    } catch (error) {
      if (mounted) showOxroMessage(context, 'Unable to export report: $error');
    }
  }

  Future<DateTime?> _pickDate(BuildContext context, DateTime initial) => showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
        builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.light(primary: OxroColors.blue)), child: child!),
      );

  Future<void> _openExportSheet() async {
    var mode = 'month';
    var month = 'Dec 2026';
    DateTime from = DateTime(2026, 12, 1);
    DateTime to = DateTime(2026, 12, 18);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(builder: (context, setSheetState) {
        final valid = mode == 'month' || !from.isAfter(to);
        final range = mode == 'month' ? month : '${_shortDate(from)} – ${_shortDate(to)}';
        return _BottomSheetFrame(
          title: 'Export Analytics Report',
          subtitle: 'Pick a month or custom date range',
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _choiceRow(['By Month', 'Custom Dates'], mode == 'month' ? 'By Month' : 'Custom Dates', (value) => setSheetState(() => mode = value == 'By Month' ? 'month' : 'dates')),
            if (mode == 'month') ...[
              const SizedBox(height: 14),
              const Text('SELECT MONTH', style: _eyebrow),
              const SizedBox(height: 9),
              Wrap(spacing: 8, runSpacing: 8, children: ['Dec 2026', 'Nov 2026', 'Oct 2026', 'Sep 2026', 'Aug 2026', 'Jul 2026'].map((value) => _sheetPill(value, month == value, () => setSheetState(() => month = value))).toList()),
            ] else ...[
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _dateField(context, 'From Date', from, () async { final picked = await _pickDate(context, from); if (picked != null) setSheetState(() => from = picked); })),
                const SizedBox(width: 10),
                Expanded(child: _dateField(context, 'To Date', to, () async { final picked = await _pickDate(context, to); if (picked != null) setSheetState(() => to = picked); })),
              ]),
              if (!valid) const Padding(padding: EdgeInsets.only(top: 7), child: Text('From Date must be on or before To Date.', style: TextStyle(color: OxroColors.red, fontSize: 11, fontWeight: FontWeight.w700))),
              const SizedBox(height: 9),
              Wrap(spacing: 8, children: [
                _sheetPill('7D', false, () => setSheetState(() { from = DateTime(2026, 12, 12); to = DateTime(2026, 12, 18); })),
                _sheetPill('MTD', false, () => setSheetState(() { from = DateTime(2026, 12, 1); to = DateTime(2026, 12, 18); })),
                _sheetPill('Nov', false, () => setSheetState(() { from = DateTime(2026, 11, 1); to = DateTime(2026, 11, 30); })),
              ]),
            ],
            const SizedBox(height: 14),
            _rangeSummary('Revenue, Orders & Dishes', range, valid),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: OutlinedButton.icon(onPressed: valid ? () { Navigator.pop(sheetContext); _export('PDF', range: range); } : null, icon: const Icon(Icons.picture_as_pdf_outlined), label: const Text('Download PDF'), style: _outlineButtonStyle)),
              const SizedBox(width: 10),
              Expanded(child: GradientButton(label: 'Download CSV', icon: Icons.download_rounded, onPressed: valid ? () { Navigator.pop(sheetContext); _export('CSV', range: range); } : null)),
            ]),
          ]),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final point = _data.points[_selectedPoint.clamp(0, _data.points.length - 1).toInt()];
    final metricValue = _metric == 'sales' ? _data.salesTotal : _data.ordersTotal;
    final axisLabels = _data.axisFor(_metric);
    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        OxroHeroHeader(
          title: 'Analytics',
          subtitle: _data.subtitle,
          leading: IconButton(onPressed: () => Navigator.pushNamed(context, '/home'), icon: const Icon(Icons.arrow_back, color: Colors.white)),
          trailing: _historyHeaderAction(),
          bottom: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _choiceRow(['Today', '7 Days', '30 Days'], _period == 'today' ? 'Today' : _period == 'week' ? '7 Days' : '30 Days', (value) => _setPeriod(value == 'Today' ? 'today' : value == '7 Days' ? 'week' : 'month'), dark: true),
            const SizedBox(height: 16),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('GROSS REVENUE', style: TextStyle(color: OxroColors.sky, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 5),
                Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 7, children: [
                  Text(metricValue, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, height: 1.05)),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: OxroColors.cyan.withValues(alpha: .18), borderRadius: BorderRadius.circular(20), border: Border.all(color: OxroColors.sky.withValues(alpha: .45))), child: Text(_data.delta, style: const TextStyle(color: Color(0xFFBAE6FD), fontSize: 10, fontWeight: FontWeight.w900))),
                ]),
                const SizedBox(height: 4),
                Text(_metric == 'sales' ? 'Sales total for selected period' : 'Completed orders for selected period', style: const TextStyle(color: OxroColors.sky, fontSize: 10)),
              ])),
              Container(padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .55), borderRadius: BorderRadius.circular(30), border: Border.all(color: OxroColors.sky.withValues(alpha: .25))), child: Row(mainAxisSize: MainAxisSize.min, children: [
                _metricPill('Sales', _metric == 'sales', () => setState(() => _metric = 'sales')),
                _metricPill('Orders', _metric == 'orders', () => setState(() => _metric = 'orders')),
              ])),
            ]),
            const SizedBox(height: 7),
            SizedBox(
              height: 160,
              width: double.infinity,
              child: LayoutBuilder(
                builder: (chartContext, constraints) => GestureDetector(
                  onTapUp: (details) {
                    const plotLeft = 36.0;
                    const plotRight = 12.0;
                    final plotWidth = (constraints.maxWidth - plotLeft - plotRight).clamp(1.0, double.infinity);
                    final relativeX = (details.localPosition.dx - plotLeft) / plotWidth;
                    final index = (relativeX * (_data.points.length - 1)).round().clamp(0, _data.points.length - 1).toInt();
                    setState(() => _selectedPoint = index);
                  },
                  child: CustomPaint(painter: _AnalyticsChartPainter(points: _data.points, metric: _metric, selectedIndex: _selectedPoint, axis: axisLabels)),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Row(children: List.generate(_data.points.length, (index) => Expanded(child: InkWell(onTap: () => setState(() => _selectedPoint = index), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(vertical: 5), decoration: BoxDecoration(color: index == _selectedPoint ? OxroColors.blue : Colors.transparent, borderRadius: BorderRadius.circular(20)), child: Text(_data.points[index].label, textAlign: TextAlign.center, style: TextStyle(color: index == _selectedPoint ? Colors.white : Colors.white70, fontSize: 10, fontWeight: index == _selectedPoint ? FontWeight.w900 : FontWeight.w600))))))),
            const SizedBox(height: 7),
            Text('${point.label} • ${_data.selectedText(point, _metric)}', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFBAE6FD), fontWeight: FontWeight.w800, fontSize: 11)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              MetricCard(label: 'Orders', value: _data.orders, note: '+9.5% wk'),
              const SizedBox(width: 9),
              MetricCard(label: 'Avg Basket', value: _data.averageBasket, note: '+₹11/order'),
              const SizedBox(width: 9),
              MetricCard(label: 'Prep Speed', value: _data.prepSpeed, note: '98.4% acc', noteColor: OxroColors.blue),
            ]),
            const SizedBox(height: 15),
            _hourlyPerformance(),
            const SizedBox(height: 15),
            _orderSplit(),
            const SizedBox(height: 15),
            _topDishes(),
            const SizedBox(height: 14),
            OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Container(width: 36, height: 36, decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.download_rounded, color: OxroColors.blue, size: 20)),
                const SizedBox(width: 10),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Download Analytics', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900, color: OxroColors.navy)), Text('Revenue, Orders & Dishes', style: TextStyle(color: OxroColors.muted, fontSize: 10.5))])),
                _smallAction('PDF', () => _export('PDF')),
                const SizedBox(width: 6),
                _smallAction('CSV', () => _export('CSV'), filled: true),
              ]),
              const SizedBox(height: 10),
              OutlinedButton.icon(onPressed: _openExportSheet, icon: const Icon(Icons.calendar_month_rounded, size: 17), label: const Text('Change Month / Dates'), style: _outlineButtonStyle),
            ])),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: () => Navigator.pushNamed(context, '/menu'), icon: const Icon(Icons.restaurant_menu_rounded), label: const Text('Manage Menu'), style: _outlineButtonStyle),
          ]),
        ),
      ]),
      bottomNavigationBar: const PartnerBottomNav(),
    );
  }

  Widget _historyHeaderAction() => Material(
        color: Colors.white.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => Navigator.pushNamed(context, '/payouts'),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            constraints: const BoxConstraints(minHeight: 33, minWidth: 70),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF93C5FD).withValues(alpha: .55)),
            ),
            child: const FittedBox(fit: BoxFit.scaleDown, child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_rounded, size: 13, color: Color(0xFFBAE6FD)),
                SizedBox(width: 3),
                Text(
                  'History',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(color: Color(0xFFBAE6FD), fontSize: 10, fontWeight: FontWeight.w900),
                ),
              ],
            )),
          ),
        ),
      );

  Widget _metricPill(String text, bool selected, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(gradient: selected ? oxroGradient : null, borderRadius: BorderRadius.circular(24)), child: Text(text, style: TextStyle(color: selected ? Colors.white : Colors.white70, fontWeight: FontWeight.w800, fontSize: 10.5))));

  Widget _hourlyPerformance() => OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SectionTitle('Peak Order Hours'),
        const SizedBox(height: 2),
        Text('${hourlySlots[_selectedHour].label} slot • ${hourlySlots[_selectedHour].orders} orders (${(hourlySlots[_selectedHour].percent * .55).round()}% share)', style: const TextStyle(color: OxroColors.blue, fontWeight: FontWeight.w800, fontSize: 11)),
        const SizedBox(height: 12),
        SizedBox(height: 125, child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: List.generate(hourlySlots.length, (index) {
          final slot = hourlySlots[index];
          final selected = index == _selectedHour;
          return Expanded(child: InkWell(onTap: () => setState(() => _selectedHour = index), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('${slot.orders}', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: selected ? OxroColors.blue : OxroColors.muted)),
            const SizedBox(height: 5),
            Expanded(child: Align(alignment: Alignment.bottomCenter, child: AnimatedContainer(duration: const Duration(milliseconds: 220), width: 17, height: 85 * slot.percent / 100, decoration: BoxDecoration(gradient: selected ? oxroGradient : null, color: selected ? null : OxroColors.navy.withValues(alpha: .19), borderRadius: BorderRadius.circular(20))))),
            const SizedBox(height: 7),
            Text(slot.label, style: TextStyle(fontSize: 9.5, fontWeight: selected ? FontWeight.w900 : FontWeight.w600, color: selected ? OxroColors.blue : OxroColors.muted)),
          ]))));
        }))),
      ]));

  Widget _orderSplit() => OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [const Expanded(child: Text('Order Split & Retention', style: TextStyle(color: OxroColors.navy, fontSize: 14.5, fontWeight: FontWeight.w900))), const Text('4.8 ★ Rating', style: TextStyle(color: OxroColors.green, fontWeight: FontWeight.w800, fontSize: 11))]),
        const SizedBox(height: 13),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: const Row(children: [Expanded(flex: 64, child: SizedBox(height: 12, child: ColoredBox(color: OxroColors.blue))), Expanded(flex: 36, child: SizedBox(height: 12, child: ColoredBox(color: OxroColors.navy)))])),
        const SizedBox(height: 7),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _LegendDot(color: OxroColors.blue, label: 'Non-Veg 64%'),
          _LegendDot(color: OxroColors.navy, label: 'Veg 36%'),
        ]),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: _miniRetention('Repeat Buyers', '41%', '+6%')),
          const SizedBox(width: 9),
          Expanded(child: _miniRetention('Menu Conv.', '14.3%', '1.8k views')),
        ]),
      ]));

  Widget _miniRetention(String label, String value, String badge) => Container(padding: const EdgeInsets.all(11), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(12)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: OxroColors.muted, fontSize: 10.5)), const SizedBox(height: 5), Row(children: [Expanded(child: Text(value, style: const TextStyle(color: OxroColors.navy, fontSize: 17, fontWeight: FontWeight.w900))), Text(badge, style: const TextStyle(color: OxroColors.green, fontSize: 9.5, fontWeight: FontWeight.w800))]) ]));

  Widget _topDishes() => OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionTitle('Top Performing Dishes', action: 'Manage menu', onAction: () => Navigator.pushNamed(context, '/menu')),
        const SizedBox(height: 7),
        ...topDishes.map((dish) => Padding(padding: const EdgeInsets.only(bottom: 13), child: Row(children: [
          Container(width: 40, height: 40, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(11)), child: dish.name == 'Paneer Butter Masala' ? Image.asset('assets/images/paneer_butter_masala.jpg', fit: BoxFit.cover) : Icon(dish.veg ? Icons.eco_rounded : Icons.restaurant_rounded, color: dish.veg ? OxroColors.green : OxroColors.red)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: Text(dish.name, style: const TextStyle(color: OxroColors.text, fontSize: 12.5, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis)), Text(dish.revenue, style: const TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w900, fontSize: 12.5))]),
            const SizedBox(height: 6),
            ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: dish.percent, minHeight: 5, backgroundColor: OxroColors.surfaceLow, valueColor: const AlwaysStoppedAnimation(OxroColors.blue))),
            const SizedBox(height: 4),
            Text('${dish.orders} orders • ${dish.share}% of revenue', style: const TextStyle(color: OxroColors.muted, fontSize: 10)),
          ])),
        ]))),
      ]));

  Widget _smallAction(String label, VoidCallback onTap, {bool filled = false}) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(22), child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7), decoration: BoxDecoration(gradient: filled ? oxroGradient : null, color: filled ? null : OxroColors.surfaceLow, border: Border.all(color: filled ? Colors.transparent : OxroColors.border), borderRadius: BorderRadius.circular(22)), child: Text(label, style: TextStyle(color: filled ? Colors.white : OxroColors.navy, fontSize: 10, fontWeight: FontWeight.w900))));
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)), const SizedBox(width: 5), Text(label, style: const TextStyle(color: OxroColors.navy, fontSize: 10.5, fontWeight: FontWeight.w800))]);
}

class _AnalyticsChartPainter extends CustomPainter {
  _AnalyticsChartPainter({required this.points, required this.metric, required this.selectedIndex, required this.axis});
  final List<AnalyticsPoint> points;
  final String metric;
  final int selectedIndex;
  final List<String> axis;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 39.0;
    const right = 7.0;
    const top = 25.0;
    const bottom = 14.0;
    final width = size.width - left - right;
    final height = size.height - top - bottom;
    final gridPaint = Paint()..color = Colors.white.withValues(alpha: .17)..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = top + height * i / 2;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), gridPaint);
      final text = TextPainter(text: TextSpan(text: axis[i], style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 9)), textDirection: TextDirection.ltr)..layout(maxWidth: left - 4);
      text.paint(canvas, Offset(0, y - 6));
    }
    final coords = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final value = metric == 'sales' ? points[i].salesValue : points[i].ordersValue;
      coords.add(Offset(left + width * i / (points.length - 1), top + height * (1 - value / 100)));
    }
    final line = Path()..moveTo(coords.first.dx, coords.first.dy);
    for (var i = 0; i < coords.length - 1; i++) {
      final current = coords[i];
      final next = coords[i + 1];
      final mid = (current.dx + next.dx) / 2;
      line.cubicTo(mid, current.dy, mid, next.dy, next.dx, next.dy);
    }
    final area = Path.from(line)..lineTo(coords.last.dx, top + height)..lineTo(coords.first.dx, top + height)..close();
    final shader = const LinearGradient(colors: [Color(0x6638BDF8), Color(0x0038BDF8)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(left, top, width, height));
    canvas.drawPath(area, Paint()..shader = shader);
    canvas.drawPath(line, Paint()..color = OxroColors.cyan..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);
    final index = selectedIndex.clamp(0, coords.length - 1).toInt();
    final active = coords[index];
    canvas.drawLine(Offset(active.dx, active.dy), Offset(active.dx, top + height), Paint()..color = OxroColors.sky.withValues(alpha: .8)..strokeWidth = 1.2);
    for (var i = 0; i < coords.length; i++) {
      final isActive = i == index;
      if (isActive) canvas.drawCircle(coords[i], 9, Paint()..color = OxroColors.cyan.withValues(alpha: .25));
      final fillPaint = Paint()..color = isActive ? OxroColors.cyan : OxroColors.navyDark;
      canvas.drawCircle(coords[i], isActive ? 5 : 3, fillPaint);
      final strokePaint = Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 1.5;
      canvas.drawCircle(coords[i], isActive ? 5 : 3, strokePaint);
    }
    final selected = points[index];
    final label = metric == 'sales' ? selected.salesText : selected.ordersText;
    final callout = '${selected.label} • $label';
    final tp = TextPainter(text: TextSpan(text: callout, style: const TextStyle(color: OxroColors.navyDark, fontWeight: FontWeight.w900, fontSize: 8.5)), textDirection: TextDirection.ltr)..layout(maxWidth: 105);
    final bubbleWidth = tp.width + 14;
    final bubbleLeft = (active.dx - bubbleWidth / 2).clamp(left, size.width - right - bubbleWidth).toDouble();
    final bubbleTop = (active.dy - 26).clamp(1, size.height - 22).toDouble();
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(bubbleLeft, bubbleTop, bubbleWidth, 18), const Radius.circular(9)), Paint()..color = const Color(0xFFBAE6FD));
    tp.paint(canvas, Offset(bubbleLeft + 7, bubbleTop + 4));
  }

  @override
  bool shouldRepaint(covariant _AnalyticsChartPainter oldDelegate) => oldDelegate.points != points || oldDelegate.metric != metric || oldDelegate.selectedIndex != selectedIndex || oldDelegate.axis != axis;
}

const _eyebrow = TextStyle(color: OxroColors.muted, fontSize: 10.5, fontWeight: FontWeight.w900, letterSpacing: .8);
const _outlineButtonStyle = ButtonStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 11)), foregroundColor: WidgetStatePropertyAll(OxroColors.navy), textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), side: WidgetStatePropertyAll(BorderSide(color: OxroColors.border)), shape: WidgetStatePropertyAll(StadiumBorder()));

class _BottomSheetFrame extends StatelessWidget {
  const _BottomSheetFrame({required this.title, required this.subtitle, required this.child});
  final String title;
  final String subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(top: false, child: Container(margin: const EdgeInsets.only(top: 50), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.fromLTRB(18, 14, 14, 14), decoration: const BoxDecoration(gradient: oxroGradient, borderRadius: BorderRadius.vertical(top: Radius.circular(24))), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: OxroColors.sky, fontSize: 11))])), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white))])),
        Flexible(child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(16, 16, 16, 20 + MediaQuery.viewInsetsOf(context).bottom), child: child)),
      ])));
}

Widget _choiceRow(List<String> options, String selected, ValueChanged<String> onSelect, {bool dark = false}) => Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: dark ? OxroColors.navyDark.withValues(alpha: .55) : OxroColors.surfaceLow, borderRadius: BorderRadius.circular(30), border: Border.all(color: dark ? OxroColors.sky.withValues(alpha: .25) : OxroColors.border.withValues(alpha: .6))), child: Row(children: options.map((option) => Expanded(child: InkWell(onTap: () => onSelect(option), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(vertical: 9), decoration: BoxDecoration(gradient: selected == option ? oxroGradient : null, borderRadius: BorderRadius.circular(24)), child: Text(option, textAlign: TextAlign.center, style: TextStyle(color: selected == option ? Colors.white : (dark ? Colors.white70 : OxroColors.navy), fontSize: 11.5, fontWeight: FontWeight.w900)))))).toList()));

Widget _sheetPill(String label, bool active, VoidCallback onTap) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(22), child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9), decoration: BoxDecoration(gradient: active ? oxroGradient : null, color: active ? null : OxroColors.surfaceLow, border: Border.all(color: active ? Colors.transparent : OxroColors.border), borderRadius: BorderRadius.circular(22)), child: Text(label, style: TextStyle(color: active ? Colors.white : OxroColors.navy, fontWeight: FontWeight.w800, fontSize: 11))));

Widget _dateField(BuildContext context, String label, DateTime value, VoidCallback onTap) => InkWell(onTap: onTap, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: OxroColors.muted, fontWeight: FontWeight.w700, fontSize: 11)), const SizedBox(height: 5), Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 12), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(12), border: Border.all(color: OxroColors.border)), child: Row(children: [const Icon(Icons.calendar_month_rounded, color: OxroColors.blue, size: 15), const SizedBox(width: 6), Expanded(child: Text(_shortDate(value), style: const TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w800, fontSize: 11)))]))]));

Widget _rangeSummary(String title, String range, bool valid) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(13), border: Border.all(color: OxroColors.border.withValues(alpha: .6)),), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: OxroColors.navy, fontWeight: FontWeight.w900, fontSize: 12)), const SizedBox(height: 3), Text('Selected: $range', style: const TextStyle(color: OxroColors.muted, fontSize: 10.5))])), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: valid ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(20)), child: Text(valid ? 'Ready' : 'Invalid', style: TextStyle(color: valid ? OxroColors.green : OxroColors.red, fontWeight: FontWeight.w900, fontSize: 10)))]));

String _shortDate(DateTime date) => '${date.day.toString().padLeft(2, '0')} ${_monthName(date.month)}';
String _monthName(int month) => const ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month];
