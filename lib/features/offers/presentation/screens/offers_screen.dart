import 'package:flutter/material.dart';

import 'package:restaurant_partner/partner_port/navigation.dart';
import 'package:restaurant_partner/partner_port/models/offer.dart';
import 'package:restaurant_partner/partner_port/theme.dart';

class ManageOffersScreen extends StatefulWidget {
  const ManageOffersScreen({super.key});
  @override
  State<ManageOffersScreen> createState() => _ManageOffersScreenState();
}

class _ManageOffersScreenState extends State<ManageOffersScreen> {
  final List<Offer> _offers = Offer.demoItems();
  String _filter = 'all';

  int _count(String status) => _offers.where((offer) => offer.status == status).length;
  List<Offer> get _visible => _filter == 'all' ? _offers : _offers.where((offer) => offer.status == _filter).toList();

  Future<void> _openOfferEditor({Offer? offer, String? presetType, String? presetCode, int? presetDiscount, int? presetMin}) async {
    final result = await showModalBottomSheet<_OfferDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OfferEditorSheet(
        offer: offer,
        presetType: presetType,
        presetCode: presetCode,
        presetDiscount: presetDiscount,
        presetMin: presetMin,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (offer != null) {
        offer.code = result.code;
        offer.type = result.type;
        offer.discount = result.discount;
        offer.minOrder = result.minOrder;
        offer.title = result.title;
        offer.audience = result.audience;
        offer.validity = 'Valid till Dec 31';
        offer.status = 'active';
      } else {
        _offers.insert(0, Offer(
          id: 'OF${DateTime.now().microsecondsSinceEpoch}',
          code: result.code,
          type: result.type,
          discount: result.discount,
          minOrder: result.minOrder,
          title: result.title,
          audience: result.audience,
          orders: 0,
          revenue: '₹0',
          validity: 'Valid till Dec 31',
          imageAsset: result.type == 'delivery' ? 'assets/images/takeaway_meal.jpg' : 'assets/images/royal_kitchens_thali.jpg',
          status: 'active',
        ));
      }
      _filter = 'all';
    });
    oxroToast(context, offer == null ? '${result.code} offer launched' : '${result.code} offer updated');
  }

  Future<void> _deleteOffer(Offer offer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Delete offer?', style: oxroHeadline(size: 16)),
        content: Text('Remove ${offer.code} from your campaigns?', style: oxroBody(size: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete', style: TextStyle(color: OxroColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _offers.removeWhere((e) => e.id == offer.id));
      oxroToast(context, '${offer.code} deleted');
    }
  }

  void _toggleOffer(Offer offer) {
    setState(() {
      offer.status = offer.status == 'active' ? 'paused' : 'active';
      offer.validity = offer.status == 'active' ? 'Valid till Dec 31' : 'Paused by partner';
    });
    oxroToast(context, '${offer.code} ${offer.status == 'active' ? 'activated' : 'paused'}');
  }

  void _onNav(String destination) => goPartnerDestination(context, destination);

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: OxroColors.background,
        body: SafeArea(bottom: false, child: Column(children: [
          _header(),
          Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 18), children: [
            _quickTemplates(),
            const SizedBox(height: 16),
            OxroSectionTitle('Your Campaigns', trailing: Text('Showing ${_visible.length} offers', style: oxroBody(size: 10.5))),
            const SizedBox(height: 9),
            _offerTabs(),
            const SizedBox(height: 10),
            if (_visible.isEmpty)
              OxroCard(padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16), child: Column(children: [const Icon(Icons.sell_outlined, size: 28, color: OxroColors.muted), const SizedBox(height: 8), Text('No offers in this tab', style: oxroHeadline(size: 13.5)), Text('Tap + Create above to launch a new promo', style: oxroBody(size: 10.5))]))
            else
              ..._visible.map(_offerCard),
            const SizedBox(height: 10),
          ])),
        ])),
        bottomNavigationBar: OxroBottomNav(current: 'home', onTap: _onNav),
      );

  Widget _header() => Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 17),
        decoration: BoxDecoration(gradient: oxroGradient, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(23)), boxShadow: const [BoxShadow(color: Color(0x220A2463), blurRadius: 12, offset: Offset(0, 4))]),
        child: Column(children: [
          Row(children: [
            IconButton(onPressed: () => goPartnerHome(context), padding: EdgeInsets.zero, constraints: const BoxConstraints.tightFor(width: 34, height: 38), icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
            const Spacer(),
            Text('Manage Offers', style: oxroHeadline(size: 17, color: Colors.white)),
            const Spacer(),
            InkWell(onTap: () => _openOfferEditor(), borderRadius: BorderRadius.circular(25), child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withValues(alpha: .2), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .45))), child: Row(children: [const Icon(Icons.add, size: 16, color: OxroColors.cyanPale), const SizedBox(width: 3), Text('Create', style: oxroHeadline(size: 10.5, color: OxroColors.cyanPale))]))),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Royal Kitchens • Promo Hub', style: oxroBody(size: 10.5, color: const Color(0xFF93C5FD))), const SizedBox(height: 7), Text('Campaign performance', style: oxroHeadline(size: 20, color: Colors.white))])),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9), decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .4), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .35))), child: Column(children: [Text('${_count('active')}', style: oxroHeadline(size: 20, color: OxroColors.cyanPale)), Text('Active offers', style: oxroBody(size: 9, color: const Color(0xFFBFDBFE)))])),
          ]),
        ]),
      );

  Widget _quickTemplates() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        OxroSectionTitle('Quick Launch Templates', trailing: Text('1-tap setup', style: oxroBody(size: 10, color: OxroColors.muted))),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: _template('assets/images/royal_kitchens_thali.jpg', '20% Off', 'Orders ₹249+', () => _openOfferEditor(presetType: 'percent', presetCode: 'SAVE20', presetDiscount: 20, presetMin: 249))),
          const SizedBox(width: 8),
          Expanded(child: _template('assets/images/chicken_biryani.jpg', 'Flat ₹60', 'Orders ₹299+', () => _openOfferEditor(presetType: 'flat', presetCode: 'FLAT60', presetDiscount: 60, presetMin: 299))),
          const SizedBox(width: 8),
          Expanded(child: _template('assets/images/takeaway_meal.jpg', 'Free Delivery', 'Orders ₹199+', () => _openOfferEditor(presetType: 'delivery', presetCode: 'FREEDEL', presetDiscount: 0, presetMin: 199))),
        ]),
      ]);

  Widget _template(String image, String title, String subtitle, VoidCallback onTap) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: OxroCard(padding: const EdgeInsets.all(9), radius: 13, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(image, width: 38, height: 38, fit: BoxFit.cover)),
          const SizedBox(height: 7), Text(title, style: oxroHeadline(size: 10.8)), const SizedBox(height: 2), Text(subtitle, style: oxroBody(size: 9.3), maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      );

  Widget _offerTabs() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: OxroColors.surfaceContainer, borderRadius: BorderRadius.circular(24), border: Border.all(color: OxroColors.outline.withValues(alpha: .5))),
        child: Row(children: [
          _tab('all', 'All (${_offers.length})'), _tab('active', 'Active (${_count('active')})'), _tab('scheduled', 'Soon (${_count('scheduled')})'), _tab('paused', 'Paused (${_count('paused')})'),
        ]),
      );

  Widget _tab(String value, String label) {
    final selected = _filter == value;
    return Expanded(child: InkWell(onTap: () => setState(() => _filter = value), borderRadius: BorderRadius.circular(22), child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3), decoration: selected ? BoxDecoration(gradient: oxroButtonGradient, borderRadius: BorderRadius.circular(22)) : null, child: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: oxroHeadline(size: 9.1, color: selected ? Colors.white : OxroColors.mutedText)))));
  }

  Widget _offerCard(Offer offer) {
    final statusColor = offer.status == 'active' ? OxroColors.green : offer.status == 'scheduled' ? OxroColors.blueBright : OxroColors.mutedText;
    final statusBg = offer.status == 'active' ? const Color(0xFFECFDF5) : offer.status == 'scheduled' ? const Color(0xFFEFF6FF) : OxroColors.surfaceContainer;
    return OxroCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset(offer.imageAsset, width: 48, height: 48, fit: BoxFit.cover)),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF93C5FD))), child: Text(offer.code, style: oxroHeadline(size: 9.8, color: const Color(0xFF1D4ED8)))),
              Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(15)), child: Text(_statusLabel(offer.status), style: oxroHeadline(size: 9, color: statusColor))),
            ]),
            const SizedBox(height: 5),
            Text(offer.title, style: oxroHeadline(size: 12.5), maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text('Min ₹${offer.minOrder} • ${offer.audience}', style: oxroBody(size: 10), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
          const SizedBox(width: 8),
          GestureDetector(onTap: () => _toggleOffer(offer), child: AnimatedContainer(duration: const Duration(milliseconds: 130), width: 40, height: 23, padding: const EdgeInsets.all(3), decoration: BoxDecoration(color: offer.status == 'active' ? OxroColors.green : OxroColors.outline, borderRadius: BorderRadius.circular(20)), child: AnimatedAlign(duration: const Duration(milliseconds: 130), alignment: offer.status == 'active' ? Alignment.centerRight : Alignment.centerLeft, child: Container(width: 17, height: 17, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 2)]))))),
        ]),
        const SizedBox(height: 11),
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(10)), child: Row(children: [
          _offerStat('Orders', '${offer.orders}'),
          _offerStat('Revenue', offer.revenue),
          _offerStat('Schedule', offer.validity, compact: true),
        ])),
        const SizedBox(height: 9),
        Row(children: [
          InkWell(onTap: () => _openOfferEditor(offer: offer), borderRadius: BorderRadius.circular(20), child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(20)), child: Row(children: [const Icon(Icons.edit, size: 14, color: OxroColors.navy), const SizedBox(width: 5), Text('Edit Offer', style: oxroHeadline(size: 10.3))]))),
          const Spacer(),
          InkWell(onTap: () => _deleteOffer(offer), borderRadius: BorderRadius.circular(20), child: Container(width: 32, height: 32, decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(20)), child: const Icon(Icons.delete_outline, size: 17, color: OxroColors.error))),
        ]),
      ]),
    );
  }

  Widget _offerStat(String label, String value, {bool compact = false}) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: oxroBody(size: 8.8)), const SizedBox(height: 3), Text(value, style: oxroHeadline(size: compact ? 9.5 : 11.5), maxLines: 1, overflow: TextOverflow.ellipsis)])));
  String _statusLabel(String status) => status == 'active' ? 'Active' : status == 'scheduled' ? 'Scheduled' : 'Paused';
}

class _OfferDraft {
  const _OfferDraft({required this.code, required this.type, required this.discount, required this.minOrder, required this.audience, required this.title});
  final String code, type, audience, title;
  final int discount, minOrder;
}

class _OfferEditorSheet extends StatefulWidget {
  const _OfferEditorSheet({this.offer, this.presetType, this.presetCode, this.presetDiscount, this.presetMin});
  final Offer? offer;
  final String? presetType, presetCode;
  final int? presetDiscount, presetMin;
  @override
  State<_OfferEditorSheet> createState() => _OfferEditorSheetState();
}

class _OfferEditorSheetState extends State<_OfferEditorSheet> {
  late final TextEditingController _code;
  late final TextEditingController _discount;
  late final TextEditingController _minimum;
  late String _type;
  late String _audience;

  @override
  void initState() {
    super.initState();
    final o = widget.offer;
    _type = o?.type ?? widget.presetType ?? 'percent';
    _code = TextEditingController(text: o?.code ?? widget.presetCode ?? 'ROYAL25');
    _discount = TextEditingController(text: (o?.discount ?? widget.presetDiscount ?? 25).toString());
    _minimum = TextEditingController(text: (o?.minOrder ?? widget.presetMin ?? 249).toString());
    _audience = o?.audience ?? 'All Customers';
  }

  @override
  void dispose() { _code.dispose(); _discount.dispose(); _minimum.dispose(); super.dispose(); }

  String get _preview {
    final disc = int.tryParse(_discount.text) ?? 0;
    final min = int.tryParse(_minimum.text) ?? 0;
    if (_type == 'percent') return '$disc% OFF on orders above ₹$min';
    if (_type == 'flat') return 'Flat ₹$disc OFF on orders above ₹$min';
    return 'Free Delivery on orders above ₹$min';
  }

  void _save() {
    final code = _code.text.trim().toUpperCase();
    final discount = int.tryParse(_discount.text) ?? 0;
    final min = int.tryParse(_minimum.text) ?? 0;
    if (code.isEmpty || code.length > 12 || min < 0 || (_type != 'delivery' && discount < 1)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid promo code, discount and minimum order value.')));
      return;
    }
    final title = _type == 'percent' ? '$discount% OFF' : _type == 'flat' ? 'Flat ₹$discount OFF' : 'Free Delivery';
    Navigator.pop(context, _OfferDraft(code: code, type: _type, discount: discount, minOrder: min, audience: _audience, title: '$title on ₹$min+'));
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(padding: EdgeInsets.only(bottom: inset), child: Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .9),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: const EdgeInsets.fromLTRB(18, 16, 14, 12), child: Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.offer == null ? 'Create New Offer' : 'Edit Offer', style: oxroHeadline(size: 16)), const SizedBox(height: 3), Text('Set discount & minimum order value', style: oxroBody(size: 10.5))])), IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: OxroColors.muted))])),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 14), children: [
          Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(24), border: Border.all(color: OxroColors.outline.withValues(alpha: .5))), child: Row(children: [
            _typeButton('percent', '% Discount'), _typeButton('flat', 'Flat ₹ Off'), _typeButton('delivery', 'Free Delivery'),
          ])),
          const SizedBox(height: 13),
          _fieldLabel('Promo Code'),
          const SizedBox(height: 5),
          TextField(controller: _code, textCapitalization: TextCapitalization.characters, maxLength: 12, onChanged: (_) => setState(() {}), style: oxroHeadline(size: 13), decoration: const InputDecoration(hintText: 'e.g. ROYAL25', counterText: '')),
          const SizedBox(height: 10),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (_type != 'delivery') Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_fieldLabel(_type == 'percent' ? 'Discount (%)' : 'Flat Off (₹)'), const SizedBox(height: 5), TextField(controller: _discount, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: '20'))])),
            if (_type != 'delivery') const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [_fieldLabel('Min Order (₹)'), const SizedBox(height: 5), TextField(controller: _minimum, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(hintText: '249'))])),
          ]),
          const SizedBox(height: 12),
          _fieldLabel('Target Customers'),
          const SizedBox(height: 5),
          DropdownButtonFormField<String>(initialValue: _audience, decoration: const InputDecoration(isDense: true), items: const [DropdownMenuItem(value: 'All Customers', child: Text('All Customers')), DropdownMenuItem(value: 'New Users Only', child: Text('New Users Only')), DropdownMenuItem(value: 'Repeat Buyers', child: Text('Repeat Buyers'))], onChanged: (value) => setState(() => _audience = value ?? 'All Customers')),
          const SizedBox(height: 13),
          Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11), decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(10), border: Border.all(color: OxroColors.outline.withValues(alpha: .5))), child: Row(children: [const Icon(Icons.visibility_outlined, size: 17, color: OxroColors.blueBright), const SizedBox(width: 8), Expanded(child: Text(_preview, style: oxroHeadline(size: 10.8)))])),
        ])),
        SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 12), child: OxroGradientButton(label: 'Launch Offer', onPressed: _save))),
      ]),
    ));
  }

  Widget _typeButton(String type, String label) {
    final selected = _type == type;
    return Expanded(child: InkWell(onTap: () => setState(() => _type = type), borderRadius: BorderRadius.circular(24), child: Container(padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 3), decoration: selected ? BoxDecoration(gradient: oxroButtonGradient, borderRadius: BorderRadius.circular(24)) : null, child: Text(label, textAlign: TextAlign.center, style: oxroHeadline(size: 9.5, color: selected ? Colors.white : OxroColors.mutedText)))));
  }

  Widget _fieldLabel(String value) => Text(value, style: oxroHeadline(size: 10.5));
}
