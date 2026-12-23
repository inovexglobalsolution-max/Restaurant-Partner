import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:restaurant_partner/partner_port/navigation.dart';
import 'package:restaurant_partner/partner_port/theme.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _period = 'week';
  String _metric = 'sales';
  int _activePoint = 5;

  final Map<String, _PeriodData> _data = {
    'today': _PeriodData(
      subtitle: 'Royal Kitchens • Today Live', salesTotal: '₹7,140', ordersTotal: '39 orders', delta: '+18.0%', orders: '39', aov: '₹183', prep: '14m', salesLabels: ['₹2k', '₹1k', '₹0'], orderLabels: ['12', '6', '0'],
      points: [
        _Point('10a', 22, 25, '₹620', '4 orders'), _Point('12p', 64, 60, '₹1,480', '8 orders'), _Point('2p', 48, 46, '₹1,120', '6 orders'), _Point('4p', 28, 30, '₹710', '4 orders'), _Point('6p', 58, 54, '₹1,290', '7 orders'), _Point('8p', 94, 90, '₹1,920', '10 orders'), _Point('10p', 38, 36, '₹840', '5 orders'),
      ],
    ),
    'week': _PeriodData(
      subtitle: 'Royal Kitchens • Dec 12 – 18', salesTotal: '₹48,250', ordersTotal: '264 orders', delta: '+14.2%', orders: '264', aov: '₹183', prep: '16m', salesLabels: ['₹10k', '₹5k', '₹0'], orderLabels: ['60', '30', '0'],
      points: [
        _Point('Mon', 52, 48, '₹5,480', '30 orders'), _Point('Tue', 44, 42, '₹4,920', '27 orders'), _Point('Wed', 62, 58, '₹6,310', '35 orders'), _Point('Thu', 55, 52, '₹5,890', '32 orders'), _Point('Fri', 78, 74, '₹7,950', '43 orders'), _Point('Sat', 94, 92, '₹9,420', '51 orders'), _Point('Sun', 82, 78, '₹8,280', '46 orders'),
      ],
    ),
    'month': _PeriodData(
      subtitle: 'Royal Kitchens • Last 30 days', salesTotal: '₹1,94,800', ordersTotal: '1,064 orders', delta: '+21.6%', orders: '1,064', aov: '₹183', prep: '16m', salesLabels: ['₹60k', '₹30k', '₹0'], orderLabels: ['350', '175', '0'],
      points: [
        _Point('W1', 60, 56, '₹41,200', '226 orders'), _Point('W2', 70, 66, '₹45,800', '251 orders'), _Point('W3', 78, 74, '₹49,550', '271 orders'), _Point('W4', 94, 90, '₹58,250', '316 orders'), _Point('Avg', 72, 68, '₹48,700', '266 orders'), _Point('Wknd', 86, 82, '₹54,100', '294 orders'), _Point('Goal', 90, 88, '₹60,000', '325 orders'),
      ],
    ),
  };


  _PeriodData get _current => _data[_period]!;
  List<_Point> get _currentPoints => _current.points;

  void _selectPeriod(String period) => setState(() {
        _period = period;
        _activePoint = period == 'today' ? 5 : period == 'week' ? 5 : 3;
      });

  void _selectPoint(int index) => setState(() => _activePoint = index.clamp(0, _currentPoints.length - 1));

  void _onNav(String destination) => goPartnerDestination(context, destination);

  @override
  Widget build(BuildContext context) {
    final point = _currentPoints[_activePoint];
    final metricValue = _metric == 'sales' ? _current.salesTotal : _current.ordersTotal;
    return Scaffold(
      backgroundColor: OxroColors.background,
      body: SafeArea(bottom: false, child: Column(children: [
        _header(metricValue, point),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 18), children: [
          _statCards(),
          const SizedBox(height: 13),
          _splitCard(),
          const SizedBox(height: 13),
          _topDishesCard(),
          const SizedBox(height: 13),
          _payoutCard(),
          const SizedBox(height: 10),
        ])),
      ])),
      bottomNavigationBar: OxroBottomNav(current: 'home', onTap: _onNav),
    );
  }

  Widget _header(String metricValue, _Point point) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 15),
        decoration: BoxDecoration(gradient: oxroGradient, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(23)), boxShadow: const [BoxShadow(color: Color(0x220A2463), blurRadius: 12, offset: Offset(0, 4))]),
        child: Column(children: [
          Row(children: [
            IconButton(onPressed: () => goPartnerHome(context), padding: EdgeInsets.zero, constraints: const BoxConstraints.tightFor(width: 34, height: 38), icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
            const Spacer(),
            Text('Analytics', style: oxroHeadline(size: 17, color: Colors.white)),
            const Spacer(),
            IconButton(onPressed: () => oxroToast(context, 'Analytics summary is ready to share.'), padding: EdgeInsets.zero, constraints: const BoxConstraints.tightFor(width: 34, height: 38), icon: const Icon(Icons.ios_share, color: Colors.white, size: 19)),
          ]),
          Align(alignment: Alignment.centerLeft, child: Text(_current.subtitle, style: oxroBody(size: 10.5, color: const Color(0xFF93C5FD)))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
            decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .42), borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .25))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_metric == 'sales' ? 'Gross Revenue' : 'Sales Orders', style: oxroBody(size: 10.5, color: const Color(0xFFBFDBFE))),
                  const SizedBox(height: 4),
                  Text(metricValue, style: oxroHeadline(size: 29, color: Colors.white)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withValues(alpha: .2), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .45)), borderRadius: BorderRadius.circular(18)), child: Text(_current.delta, style: oxroHeadline(size: 10.5, color: OxroColors.cyanPale))),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                _metricButton('sales', 'Sales'), const SizedBox(width: 7), _metricButton('orders', 'Orders'),
                const Spacer(),
                ...[
                  ('today', 'Today'), ('week', '7 Days'), ('month', '30 Days'),
                ].map((item) => Padding(padding: const EdgeInsets.only(left: 4), child: _periodButton(item.$1, item.$2))),
              ]),
              const SizedBox(height: 8),
              SizedBox(height: 158, child: LayoutBuilder(builder: (context, constraints) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) {
                  final x = details.localPosition.dx;
                  final width = constraints.maxWidth;
                  final index = ((x / width) * _currentPoints.length).floor().clamp(0, _currentPoints.length - 1).toInt();
                  _selectPoint(index);
                },
                child: CustomPaint(size: Size(constraints.maxWidth, 158), painter: _AnalyticsChartPainter(data: _current, metric: _metric, activeIndex: _activePoint, activePoint: point)),
              ))),
              const SizedBox(height: 2),
              Row(children: List.generate(_currentPoints.length, (i) {
                final active = i == _activePoint;
                return Expanded(
                  child: InkWell(
                    onTap: () => _selectPoint(i),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: active ? BoxDecoration(gradient: oxroButtonGradient, borderRadius: BorderRadius.circular(20)) : null,
                      child: Text(_currentPoints[i].label, textAlign: TextAlign.center, style: oxroHeadline(size: 9.5, color: active ? Colors.white : Colors.white.withValues(alpha: .7))),
                    ),
                  ),
                );
              })),
            ]),
          ),
        ]),
      );

  Widget _metricButton(String value, String label) {
    final selected = _metric == value;
    return InkWell(onTap: () => setState(() => _metric = value), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(gradient: selected ? oxroButtonGradient : null, color: selected ? null : Colors.white.withValues(alpha: .07), borderRadius: BorderRadius.circular(20)), child: Text(label, style: oxroHeadline(size: 9.5, color: Colors.white))));
  }

  Widget _periodButton(String value, String label) {
    final selected = _period == value;
    return InkWell(onTap: () => _selectPeriod(value), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(gradient: selected ? oxroButtonGradient : null, borderRadius: BorderRadius.circular(20)), child: Text(label, style: oxroHeadline(size: 9.3, color: Colors.white.withValues(alpha: selected ? 1 : .75)))));
  }

  Widget _statCards() => Row(children: [
        Expanded(child: _statCard('Orders', _current.orders, '+9.5% wk', Icons.shopping_bag_outlined)),
        const SizedBox(width: 8),
        Expanded(child: _statCard('Avg Basket', _current.aov, '+₹11/order', Icons.shopping_basket_outlined)),
        const SizedBox(width: 8),
        Expanded(child: _statCard('Prep Speed', _current.prep, '98.4% acc', Icons.timer_outlined)),
      ]);

  Widget _statCard(String label, String value, String note, IconData icon) => OxroCard(padding: const EdgeInsets.all(10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: OxroColors.blueBright, size: 18), const SizedBox(height: 9),
        Text(value, style: oxroHeadline(size: 17)), const SizedBox(height: 2),
        Text(label, style: oxroBody(size: 9.5, color: OxroColors.mutedText, weight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(note, style: oxroBody(size: 8.7, color: OxroColors.green, weight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
      ]));

  Widget _splitCard() => OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        OxroSectionTitle('Order Split & Retention'),
        const SizedBox(height: 13),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('4.8 ★', style: oxroHeadline(size: 20, color: OxroColors.navy)), Text('Rating', style: oxroBody(size: 10))])),
          Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Text('Non-Veg', style: oxroBody(size: 10)), const Spacer(), Text('64%', style: oxroHeadline(size: 10))]),
            const SizedBox(height: 5), ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(value: .64, minHeight: 7, backgroundColor: Color(0xFFEDEDFB), color: OxroColors.blueBright)),
            const SizedBox(height: 7),
            Row(children: [Text('Veg', style: oxroBody(size: 10)), const Spacer(), Text('36%', style: oxroHeadline(size: 10))]),
            const SizedBox(height: 5), ClipRRect(borderRadius: BorderRadius.circular(20), child: const LinearProgressIndicator(value: .36, minHeight: 7, backgroundColor: Color(0xFFEDEDFB), color: Color(0xFF34A853))),
          ])),
        ]),
        const Divider(height: 22, color: OxroColors.outline),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('41%', style: oxroHeadline(size: 19)), Text('Repeat Buyers', style: oxroBody(size: 9.5)), Text('+6%', style: oxroBody(size: 9, color: OxroColors.green, weight: FontWeight.w600))])),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('14.3%', style: oxroHeadline(size: 19)), Text('Menu Conv.', style: oxroBody(size: 9.5)), Text('1.8k views', style: oxroBody(size: 9, color: OxroColors.muted))])),
        ]),
      ]));

  Widget _topDishesCard() => OxroCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        OxroSectionTitle('Top Performing Dishes', trailing: TextButton(onPressed: () => Navigator.pushNamed(context, '/menu'), style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 24), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text('Manage menu', style: oxroHeadline(size: 10.5, color: OxroColors.blueBright)))),
        const SizedBox(height: 8),
        _topDish('assets/images/chicken_biryani.jpg', 'Chicken Biryani', '₹8,640', '48 orders • 18% of revenue'),
        const Divider(height: 15, color: OxroColors.outline),
        _topDish('assets/images/paneer_butter_masala.jpg', 'Paneer Butter Masala', '₹4,480', '28 orders • 11% of revenue'),
        const Divider(height: 15, color: OxroColors.outline),
        _topDish('assets/images/masala_dosa.jpg', 'Masala Dosa', '₹3,840', '32 orders • 9% of revenue'),
      ]));

  Widget _topDish(String image, String name, String value, String subtitle) => Row(children: [
        ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset(image, width: 48, height: 48, fit: BoxFit.cover)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: oxroHeadline(size: 11.5)), const SizedBox(height: 3), Text(subtitle, style: oxroBody(size: 9.5))])),
        Text(value, style: oxroHeadline(size: 12, color: OxroColors.blueBright)),
      ]);

  Widget _payoutCard() => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFFBFDBFE))), child: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.account_balance_wallet_outlined, color: OxroColors.blueBright)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Next Payout: ₹14,620', style: oxroHeadline(size: 12, color: OxroColors.navy)), Text('Expected on Mon', style: oxroBody(size: 10, color: OxroColors.mutedText))])),
        const Icon(Icons.arrow_forward, size: 18, color: OxroColors.blueBright),
      ]));
}

class _PeriodData {
  _PeriodData({required this.subtitle, required this.salesTotal, required this.ordersTotal, required this.delta, required this.orders, required this.aov, required this.prep, required this.salesLabels, required this.orderLabels, required this.points});
  final String subtitle, salesTotal, ordersTotal, delta, orders, aov, prep;
  final List<String> salesLabels, orderLabels;
  final List<_Point> points;
}

class _Point {
  const _Point(this.label, this.sales, this.orders, this.salesText, this.ordersText);
  final String label;
  final double sales;
  final double orders;
  final String salesText;
  final String ordersText;
}

class _AnalyticsChartPainter extends CustomPainter {
  _AnalyticsChartPainter({required this.data, required this.metric, required this.activeIndex, required this.activePoint});
  final _PeriodData data;
  final String metric;
  final int activeIndex;
  final _Point activePoint;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0, right = 8.0, top = 25.0, bottom = 16.0;
    final plotWidth = size.width - left - right;
    final plotHeight = size.height - top - bottom;
    final yLabels = metric == 'sales' ? data.salesLabels : data.orderLabels;
    final labelStyle = const TextStyle(color: Color(0x99FFFFFF), fontSize: 9.5, fontFamily: 'Rubik');
    for (var i = 0; i < 3; i++) {
      final y = top + plotHeight * i / 2;
      final paint = Paint()..color = Colors.white.withValues(alpha: i == 2 ? .22 : .13)..strokeWidth = 1;
      double x = left;
      while (x < size.width - right) {
        canvas.drawLine(Offset(x, y), Offset(math.min(x + 4, size.width - right).toDouble(), y), paint);
        x += 7;
      }
      final tp = TextPainter(text: TextSpan(text: yLabels[i], style: labelStyle), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }
    final points = data.points.asMap().entries.map((e) {
      final v = metric == 'sales' ? e.value.sales : e.value.orders;
      return Offset(left + (plotWidth * e.key / (data.points.length - 1)), top + plotHeight - v / 100 * plotHeight);
    }).toList();
    final curve = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i], p1 = points[i + 1];
      final mid = (p0.dx + p1.dx) / 2;
      curve.cubicTo(mid, p0.dy, mid, p1.dy, p1.dx, p1.dy);
    }
    final area = Path.from(curve)..lineTo(points.last.dx, top + plotHeight)..lineTo(points.first.dx, top + plotHeight)..close();
    canvas.drawPath(area, Paint()..shader = const LinearGradient(colors: [Color(0x6638BDF8), Color(0x00071F57)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(left, top, plotWidth, plotHeight)));
    canvas.drawPath(curve, Paint()..style = PaintingStyle.stroke..strokeWidth = 3.2..strokeCap = StrokeCap.round..shader = const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFFBAE6FD)]).createShader(Rect.fromLTWH(left, top, plotWidth, plotHeight)));
    final active = points[activeIndex];
    canvas.drawLine(Offset(active.dx, active.dy), Offset(active.dx, top + plotHeight), Paint()..color = const Color(0xFF60A5FA)..strokeWidth = 1.2);
    canvas.drawCircle(active, 9, Paint()..color = const Color(0x5538BDF8));
    canvas.drawCircle(active, 5, Paint()..color = const Color(0xFF38BDF8));
    canvas.drawCircle(active, 5, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = Colors.white);
    for (var i = 0; i < points.length; i++) {
      if (i == activeIndex) continue;
      canvas.drawCircle(points[i], 3.2, Paint()..color = OxroColors.navyDark);
      canvas.drawCircle(points[i], 3.2, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = Colors.white);
    }
    final callout = metric == 'sales' ? '${activePoint.label} • ${activePoint.salesText}' : '${activePoint.label} • ${activePoint.ordersText}';
    final tp = TextPainter(text: TextSpan(text: callout, style: const TextStyle(color: OxroColors.navyDark, fontSize: 9, fontWeight: FontWeight.w800, fontFamily: 'PlusJakartaSans')), textDirection: TextDirection.ltr)..layout(maxWidth: 112);
    final bubbleWidth = math.max(92.0, tp.width + 15).toDouble();
    final bx = (active.dx - bubbleWidth / 2).clamp(left, size.width - right - bubbleWidth).toDouble();
    final by = math.max(1.0, active.dy - 27).toDouble();
    final bubble = RRect.fromRectAndRadius(Rect.fromLTWH(bx, by, bubbleWidth, 19), const Radius.circular(10));
    canvas.drawRRect(bubble, Paint()..color = OxroColors.cyanPale);
    tp.paint(canvas, Offset(bx + (bubbleWidth - tp.width) / 2, by + 4));
  }

  @override
  bool shouldRepaint(covariant _AnalyticsChartPainter oldDelegate) => oldDelegate.data != data || oldDelegate.metric != metric || oldDelegate.activeIndex != activeIndex;
}
