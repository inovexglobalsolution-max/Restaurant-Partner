import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/offers_repository.dart';

class _Offer {
  _Offer({
    required this.title,
    required this.detail,
    required this.icon,
    this.isActive = true,
    this.id = '',
  });

  final String title;
  final String detail;
  final IconData icon;
  final String id;
  bool isActive;

  static _Offer fromPartnerOffer(PartnerOffer offer) {
    final text = '${offer.title} ${offer.detail}'.toLowerCase();
    final icon = text.contains('delivery')
        ? Icons.delivery_dining_rounded
        : text.contains('combo') || text.contains('weekend')
        ? Icons.local_offer_rounded
        : Icons.percent_rounded;
    final detail = offer.detail.isNotEmpty
        ? offer.detail
        : offer.validUntil != null
        ? 'Valid until ${offer.validUntil!.day}/${offer.validUntil!.month}/${offer.validUntil!.year}'
        : offer.discountPercent != null
        ? '${offer.discountPercent}% OFF'
        : 'Limited period offer';
    return _Offer(
      id: offer.id,
      title: offer.title,
      detail: detail,
      icon: icon,
      isActive: offer.isActive,
    );
  }
}

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key, this.repository = const OffersRepository()});

  final OffersRepository repository;

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen>
    with SingleTickerProviderStateMixin {
  final List<_Offer> _offers = [
    _Offer(
      title: '20% OFF on Lunch',
      detail: 'Weekdays · 12 PM – 4 PM',
      icon: Icons.percent_rounded,
    ),
    _Offer(
      title: 'Free Delivery above ₹299',
      detail: 'All prepaid orders · Always on',
      icon: Icons.delivery_dining_rounded,
    ),
    _Offer(
      title: 'Weekend Combo · 15% OFF',
      detail: 'Saturday & Sunday · Combo meals only',
      icon: Icons.local_offer_rounded,
      isActive: false,
    ),
  ];

  late final AnimationController _entrance;
  late final Animation<double> _bannerFade;
  late final Animation<Offset> _bannerSlide;
  late List<Animation<double>> _rowFades;
  late List<Animation<Offset>> _rowSlides;

  @override
  void initState() {
    super.initState();
    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _bannerFade = CurvedAnimation(
      parent: _entrance,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
    );
    _bannerSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(_bannerFade);
    _buildRowAnimations();
    _entrance.forward();
    _loadOffers();
  }

  void _buildRowAnimations() {
    _rowFades = List.generate(_offers.length + 4, (i) {
      final start = 0.20 + i * 0.10;
      return CurvedAnimation(
        parent: _entrance,
        curve: Interval(start, (start + 0.45).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic),
      );
    });
    _rowSlides = List.generate(
      _rowFades.length,
      (i) => Tween<Offset>(
        begin: const Offset(0, 0.22),
        end: Offset.zero,
      ).animate(_rowFades[i]),
    );
  }

  Future<void> _loadOffers() async {
    final offers = await widget.repository.fetchOffers();
    if (!mounted) return;
    setState(() {
      _offers
        ..clear()
        ..addAll(offers.map(_Offer.fromPartnerOffer));
      _buildRowAnimations();
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  Future<void> _toggleOffer(_Offer offer, bool value) async {
    final ok = await widget.repository.setActive(offer.id, value);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update offer on the server.')),
      );
      return;
    }
    setState(() => offer.isActive = value);
  }

  Future<void> _openAddOfferSheet() async {
    final added = await showModalBottomSheet<_Offer>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _AddOfferSheet(repository: widget.repository),
    );
    if (added == null || !mounted) return;
    setState(() {
      _offers.insert(0, added);
      _buildRowAnimations();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${added.title}" added to offers')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = _offers.where((o) => o.isActive).length;
    return Scaffold(
      backgroundColor: const Color(0xFF050F28),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D2148), Color(0xFF081A3C), Color(0xFF050F28)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -70,
              top: -70,
              child: IgnorePointer(
                child: Container(
                  width: 230,
                  height: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFF7A1A).withValues(alpha: 0.35),
                        const Color(0xFFFF7A1A).withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildTopBar(context, activeCount),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                      children: [
                        _buildBanner(),
                        const SizedBox(height: 18),
                        const Text(
                          'YOUR OFFERS',
                          style: TextStyle(
                            color: Color(0xFFC4D2E8),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0; i < _offers.length; i++) ...[
                          FadeTransition(
                            opacity: _rowFades[i],
                            child: SlideTransition(
                              position: _rowSlides[i],
                              child: _buildOfferCard(_offers[i]),
                            ),
                          ),
                          if (i != _offers.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, int activeCount) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0x14FFFFFF), width: 1),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Manage Offers',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Restaurant Partner · Promotions',
                  style: TextStyle(
                    color: Color(0xFF8FA8C8),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Add offer',
            onPressed: _openAddOfferSheet,
            icon: Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [OxroColors.orangeBright, OxroColors.orangeDeep],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66FF6A00),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildBanner() {
    return FadeTransition(
      opacity: _bannerFade,
      child: SlideTransition(
        position: _bannerSlide,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFF8A00),
                  Color(0xFFFF6A00),
                  Color(0xFFE85D00),
                ],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'FEATURED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'FLAT 50%\nOFF TODAY!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                          letterSpacing: 0.3,
                          shadows: [
                            Shadow(
                              color: Color(0x66220000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF22C55E),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x8822C55E),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'LIVE to customers',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Image.asset(
                  'assets/images/dashboard/offer_burger_50off.png',
                  height: 120,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOfferCard(_Offer offer) {
    return _frostedCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: OxroColors.orangeLight.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: OxroColors.orangeLight.withValues(alpha: 0.40),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.local_offer_rounded,
                size: 22,
                color: OxroColors.orangeLight,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    offer.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFFC4D2E8),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: offer.isActive
                              ? const Color(0xFF34D399)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        offer.isActive ? 'Active' : 'Paused',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: offer.isActive
                              ? const Color(0xFF34D399)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: offer.isActive,
              onChanged: (v) => _toggleOffer(offer, v),
              activeThumbColor: Colors.white,
              activeTrackColor: OxroColors.orange,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFF3B4A63),
            ),
          ],
        ),
      ),
    );
  }

  Widget _frostedCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0x12FFFFFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0x1FFFFFFF), width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _AddOfferSheet extends StatefulWidget {
  const _AddOfferSheet({required this.repository});

  final OffersRepository repository;

  @override
  State<_AddOfferSheet> createState() => _AddOfferSheetState();
}

class _AddOfferSheetState extends State<_AddOfferSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _discountController = TextEditingController();
  int _validityDays = 7;
  bool _isActive = true;

  @override
  void dispose() {
    _titleController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleController.text.trim();
    final discountText = _discountController.text.trim().replaceAll('%', '').trim();
    final discount = int.tryParse(discountText) ?? 0;
    final created = await widget.repository.create(
      title: title,
      description: 'Valid for $_validityDays days',
      discountPercent: discount,
      validUntil: DateTime.now().add(Duration(days: _validityDays)),
      isActive: _isActive,
    );
    if (!mounted) return;
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save offer on the server.')),
      );
      return;
    }
    Navigator.of(context).pop(
      _Offer(
        id: created.id,
        title: discount > 0 ? '$discount% OFF · $title' : title,
        detail: 'Valid for $_validityDays days',
        icon: Icons.local_offer_rounded,
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + inset),
      decoration: const BoxDecoration(
        color: Color(0xFF0D2148),
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        border: Border(
          top: BorderSide(color: Color(0x1FFFFFFF), width: 1),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(
                  Icons.local_offer_rounded,
                  color: OxroColors.orangeLight,
                  size: 20,
                ),
                SizedBox(width: 8),
                Text(
                  'Add New Offer',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildField(
              controller: _titleController,
              label: 'Offer title',
              hint: 'e.g. Happy Hours Special',
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter offer title' : null,
            ),
            const SizedBox(height: 12),
            _buildField(
              controller: _discountController,
              label: 'Discount (%)',
              hint: 'e.g. 20',
              keyboardType: TextInputType.number,
              validator: (v) {
                final text = v?.trim() ?? '';
                if (text.isEmpty) return null;
                final value = int.tryParse(text);
                if (value == null || value < 1 || value > 90) {
                  return 'Enter 1–90';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            const Text(
              'Validity',
              style: TextStyle(
                color: Color(0xFFC4D2E8),
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [3, 7, 14, 30].map((days) {
                final selected = _validityDays == days;
                return ChoiceChip(
                  label: Text('$days days'),
                  selected: selected,
                  onSelected: (_) => setState(() => _validityDays = days),
                  selectedColor: OxroColors.orange,
                  backgroundColor: const Color(0x12FFFFFF),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : const Color(0xFFC4D2E8),
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                  side: BorderSide(
                    color: selected
                        ? Colors.transparent
                        : const Color(0x1FFFFFFF),
                  ),
                  shape: const StadiumBorder(),
                  showCheckmark: false,
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Activate immediately',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                  activeThumbColor: Colors.white,
                  activeTrackColor: OxroColors.orange,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFF3B4A63),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  gradient: LinearGradient(
                    colors: [OxroColors.orangeBright, OxroColors.orangeDeep],
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: _submit,
                    child: const Center(
                      child: Text(
                        'Add Offer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Color(0xFF8FA8C8)),
        hintStyle: const TextStyle(color: Color(0xFF5B6B82)),
        filled: true,
        fillColor: const Color(0x12FFFFFF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0x1FFFFFFF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: OxroColors.orangeLight, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
        ),
        errorStyle: const TextStyle(color: Color(0xFFF87171)),
      ),
    );
  }
}
