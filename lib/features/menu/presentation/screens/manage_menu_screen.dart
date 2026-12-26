import 'package:flutter/material.dart';

import 'package:restaurant_partner/partner_port/navigation.dart';
import 'package:restaurant_partner/partner_port/models/dish.dart';
import 'package:restaurant_partner/partner_port/theme.dart';

class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key});

  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  final TextEditingController _search = TextEditingController();
  final List<Dish> _dishes = Dish.demoItems();
  String _stockFilter = 'all';
  String _dietFilter = 'all';
  bool _allCollapsed = false;
  final Map<String, bool> _expanded = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  int get _inStock => _dishes.where((d) => d.available).length;
  int get _outOfStock => _dishes.length - _inStock;
  List<String> get _categories {
    final values = <String>[];
    for (final dish in _dishes) {
      if (!values.contains(dish.category)) values.add(dish.category);
    }
    return values;
  }

  List<Dish> _filtered(String category) => _dishes.where((d) {
        final query = _search.text.trim().toLowerCase();
        final searchMatch = query.isEmpty || d.name.toLowerCase().contains(query) || d.category.toLowerCase().contains(query);
        final stockMatch = _stockFilter == 'all' || (_stockFilter == 'in' && d.available) || (_stockFilter == 'out' && !d.available);
        final dietMatch = _dietFilter == 'all' || d.foodType == _dietFilter;
        return d.category == category && searchMatch && stockMatch && dietMatch;
      }).toList();

  Future<void> _openEditor({Dish? dish}) async {
    final result = await showModalBottomSheet<Dish>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => _DishEditorSheet(dish: dish, categories: _categories),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = _dishes.indexWhere((e) => e.id == result.id);
      if (index >= 0) {
        _dishes[index] = result;
      } else {
        _dishes.insert(0, result);
        _expanded[result.category] = true;
      }
      _allCollapsed = false;
    });
    oxroToast(context, dish == null ? 'Added to ${result.category}' : 'Item updated in ${result.category}');
  }

  Future<void> _deleteDish(Dish dish) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Menu Item?', style: oxroHeadline(size: 16)),
        content: Text('Are you sure you want to delete ${dish.name} from your menu?', style: oxroBody(size: 13)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Delete', style: TextStyle(color: OxroColors.error, fontWeight: FontWeight.w700))),
        ],
      ),
    );
    if (accepted == true && mounted) {
      setState(() => _dishes.removeWhere((e) => e.id == dish.id));
      oxroToast(context, '${dish.name} deleted');
    }
  }

  void _toggleAvailability(Dish dish) {
    setState(() {
      final index = _dishes.indexWhere((e) => e.id == dish.id);
      _dishes[index] = dish.copyWith(available: !dish.available);
    });
    oxroToast(context, '${dish.name}${dish.available ? ' marked Out of Stock' : ' marked In Stock'}');
  }

  void _onNav(String destination) => goPartnerDestination(context, destination);

  @override
  Widget build(BuildContext context) {
    final visibleTotal = _categories.fold<int>(0, (sum, category) => sum + _filtered(category).length);
    return Scaffold(
      backgroundColor: OxroColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          _buildHeader(),
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 18), children: [
              _buildFilters(),
              const SizedBox(height: 13),
              if (visibleTotal == 0)
                OxroCard(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
                  child: Column(children: [
                    const Icon(Icons.search_off, size: 34, color: OxroColors.muted),
                    const SizedBox(height: 9),
                    Text('No menu items found', style: oxroHeadline(size: 15)),
                    const SizedBox(height: 3),
                    Text('Try clearing your search or switching stock/dietary filters.', style: oxroBody(size: 11.5), textAlign: TextAlign.center),
                  ]),
                )
              else
                ..._categories.map(_buildCategory),
              const SizedBox(height: 3),
              OxroGradientButton(label: 'Add New Item', icon: Icons.add, height: 50, onPressed: () => _openEditor()),
              const SizedBox(height: 10),
            ]),
          ),
        ]),
      ),
      bottomNavigationBar: OxroBottomNav(current: 'home', onTap: _onNav),
    );
  }

  Widget _buildHeader() => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 9, 16, 17),
        decoration: BoxDecoration(gradient: oxroGradient, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(23)), boxShadow: const [BoxShadow(color: Color(0x220A2463), blurRadius: 12, offset: Offset(0, 4))]),
        child: Stack(children: [
          Positioned(right: -45, top: -58, child: Container(width: 180, height: 180, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF38BDF8).withValues(alpha: .16)))),
          Column(children: [
            Row(children: [
              IconButton(onPressed: () => goPartnerHome(context), padding: EdgeInsets.zero, constraints: const BoxConstraints.tightFor(width: 32, height: 38), icon: const Icon(Icons.arrow_back, color: Colors.white, size: 22)),
              const Spacer(),
              Text('Manage Menu', style: oxroHeadline(size: 17, color: Colors.white)),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _openEditor(),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withValues(alpha: .2), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .5))), child: Row(children: [const Icon(Icons.add, size: 16, color: OxroColors.cyanPale), const SizedBox(width: 3), Text('Add', style: oxroHeadline(size: 11.5, color: OxroColors.cyanPale))])),
              ),
            ]),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: OxroColors.navyDark.withValues(alpha: .48), borderRadius: BorderRadius.circular(13), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .25))),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(9), child: Image.asset('assets/images/royal_kitchens_thali.jpg', width: 42, height: 42, fit: BoxFit.cover)),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Royal Kitchens Menu', style: oxroHeadline(size: 12.5, color: Colors.white)),
                  const SizedBox(height: 3),
                  Text('${_dishes.length} dishes • $_inStock in stock', style: oxroBody(size: 10.5, color: const Color(0xFF93C5FD))),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFF38BDF8).withValues(alpha: .2), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF60A5FA).withValues(alpha: .4))), child: Text('Live', style: oxroHeadline(size: 10, color: OxroColors.cyanPale))),
              ]),
            ),
          ]),
        ]),
      );

  Widget _buildFilters() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          style: oxroBody(size: 13, color: OxroColors.onSurface),
          decoration: InputDecoration(
            hintText: 'Search items or categories...',
            prefixIcon: const Icon(Icons.search, size: 20, color: OxroColors.muted),
            suffixIcon: _search.text.isEmpty ? null : IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () { _search.clear(); setState(() {}); }),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: OxroColors.surfaceContainer, borderRadius: BorderRadius.circular(30), border: Border.all(color: OxroColors.outline.withValues(alpha: .55))),
          child: Row(children: [
            _stockTab('all', 'All (${_dishes.length})'),
            _stockTab('in', 'In Stock ($_inStock)'),
            _stockTab('out', 'Out of Stock ($_outOfStock)'),
          ]),
        ),
        const SizedBox(height: 11),
        Row(children: [
          _dietChip('all', 'All Types'),
          const SizedBox(width: 8),
          _dietChip('Veg', 'Veg', veg: true),
          const SizedBox(width: 8),
          _dietChip('Non-Veg', 'Non-Veg', veg: false),
          const Spacer(),
          TextButton(onPressed: () => setState(() { _allCollapsed = !_allCollapsed; for (final cat in _categories) { _expanded[cat] = !_allCollapsed; } }), style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 28), tapTargetSize: MaterialTapTargetSize.shrinkWrap), child: Text(_allCollapsed ? 'Expand all' : 'Collapse all', style: oxroHeadline(size: 10.5, color: OxroColors.blueBright))),
        ]),
      ]);

  Widget _stockTab(String value, String label) {
    final active = _stockFilter == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => setState(() => _stockFilter = value),
        child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3), decoration: active ? BoxDecoration(gradient: oxroButtonGradient, borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x180A2463), blurRadius: 4)]) : null, child: Text(label, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: oxroHeadline(size: 10.2, color: active ? Colors.white : OxroColors.mutedText))),
      ),
    );
  }

  Widget _dietChip(String value, String label, {bool? veg}) {
    final active = _dietFilter == value;
    final color = veg == true ? OxroColors.green : veg == false ? OxroColors.error : OxroColors.navy;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => setState(() => _dietFilter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: active ? OxroColors.navy : Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: active ? OxroColors.navy : OxroColors.outline.withValues(alpha: .7))),
        child: Row(children: [
          if (veg != null) ...[
            Container(width: 13, height: 13, decoration: BoxDecoration(borderRadius: BorderRadius.circular(3), border: Border.all(color: active ? Colors.white : color, width: 1.2)), child: Center(child: Container(width: 5, height: 5, decoration: BoxDecoration(color: active ? Colors.white : color, shape: BoxShape.circle)))),
            const SizedBox(width: 5),
          ],
          Text(label, style: oxroHeadline(size: 10.5, color: active ? Colors.white : OxroColors.onSurface)),
        ]),
      ),
    );
  }

  Widget _buildCategory(String category) {
    final items = _filtered(category);
    if (items.isEmpty) return const SizedBox.shrink();
    final expanded = _expanded[category] ?? !_allCollapsed;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: OxroColors.outline.withValues(alpha: .55)), boxShadow: const [BoxShadow(color: Color(0x070A2463), blurRadius: 5, offset: Offset(0, 1))]),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        InkWell(
          onTap: () => setState(() => _expanded[category] = !expanded),
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12), color: OxroColors.surfaceLow.withValues(alpha: .7), child: Row(children: [
            Expanded(child: Text(category, style: oxroHeadline(size: 14))),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: OxroColors.outline.withValues(alpha: .55)), borderRadius: BorderRadius.circular(18)), child: Text('${items.length}', style: oxroHeadline(size: 10.5, color: OxroColors.mutedText))),
            const SizedBox(width: 8),
            Icon(expanded ? Icons.expand_less : Icons.expand_more, color: OxroColors.muted),
          ])),
        ),
        if (expanded)
          ...items.asMap().entries.map((entry) => Column(children: [
                if (entry.key > 0) Divider(height: 1, color: OxroColors.outline.withValues(alpha: .38)),
                _dishCard(entry.value),
              ])),
      ]),
    );
  }

  Widget _dishCard(Dish dish) {
    return Container(
      color: dish.available ? Colors.white : OxroColors.surfaceLow,
      padding: const EdgeInsets.all(12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            _FoodTypeIcon(isVeg: dish.foodType == 'Veg'),
            if (dish.bestseller) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFFFF3CD), borderRadius: BorderRadius.circular(4)), child: Text('BESTSELLER', style: oxroHeadline(size: 8.5, color: const Color(0xFF8A5B00)))),
            if (!dish.available) Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: const Color(0xFFFFDAD6), borderRadius: BorderRadius.circular(4)), child: Text('OUT OF STOCK', style: oxroHeadline(size: 8.5, color: OxroColors.error))),
          ]),
          const SizedBox(height: 6),
          Text(dish.name, style: oxroHeadline(size: 14, color: OxroColors.onSurface)),
          const SizedBox(height: 3),
          Row(children: [Text('₹${dish.price}', style: oxroHeadline(size: 14, color: OxroColors.onSurface)), const SizedBox(width: 5), Expanded(child: Text('• GST ${_gstText(dish.gst)} • ${_portion(dish)}', style: oxroBody(size: 10, color: OxroColors.muted), maxLines: 1, overflow: TextOverflow.ellipsis))]),
          const SizedBox(height: 4),
          Text(dish.description, style: oxroBody(size: 10.5), maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          Wrap(spacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
            InkWell(onTap: () => _openEditor(dish: dish), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.edit, size: 14, color: OxroColors.blueBright), const SizedBox(width: 3), Text('Edit', style: oxroHeadline(size: 10.8, color: OxroColors.blueBright))])),
            InkWell(onTap: () => _deleteDish(dish), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.delete_outline, size: 15, color: OxroColors.error), const SizedBox(width: 3), Text('Delete', style: oxroHeadline(size: 10.8, color: OxroColors.error))])),
            Text('${dish.orders} orders', style: oxroBody(size: 10, color: OxroColors.muted)),
          ]),
        ])),
        const SizedBox(width: 10),
        Column(children: [
          ClipRRect(borderRadius: BorderRadius.circular(10), child: Opacity(opacity: dish.available ? 1 : .6, child: Image.asset(dish.imageAsset, width: 78, height: 78, fit: BoxFit.cover))),
          const SizedBox(height: 7),
          Row(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(
              onTap: () => _toggleAvailability(dish),
              child: AnimatedContainer(duration: const Duration(milliseconds: 140), width: 36, height: 20, padding: const EdgeInsets.all(2), decoration: BoxDecoration(color: dish.available ? OxroColors.blueBright : OxroColors.outline, borderRadius: BorderRadius.circular(20)), child: AnimatedAlign(duration: const Duration(milliseconds: 140), alignment: dish.available ? Alignment.centerRight : Alignment.centerLeft, child: Container(width: 16, height: 16, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 2)]))),),
            ),
            const SizedBox(width: 5),
            Text(dish.available ? 'In Stock' : 'Off', style: oxroHeadline(size: 9.5, color: dish.available ? OxroColors.green : OxroColors.error)),
          ]),
        ]),
      ]),
    );
  }

  String _gstText(double value) => value == value.roundToDouble() ? value.toInt().toString() : value.toString();
  String _portion(Dish dish) {
    if (dish.name == 'Chicken Biryani') return 'Serves 1';
    if (dish.name == 'Veg Fried Rice') return 'Serves 1';
    if (dish.name == 'Paneer Butter Masala') return '300ml';
    if (dish.name == 'Pepper Chicken Roast') return '6 pcs';
    if (dish.name == 'Masala Dosa') return '1 pc';
    return 'Customizable';
  }
}

class _FoodTypeIcon extends StatelessWidget {
  const _FoodTypeIcon({required this.isVeg});
  final bool isVeg;
  @override
  Widget build(BuildContext context) {
    final color = isVeg ? OxroColors.green : OxroColors.error;
    return Container(width: 14, height: 14, decoration: BoxDecoration(border: Border.all(color: color, width: 1.2), borderRadius: BorderRadius.circular(3)), child: Center(child: Container(width: 5, height: 5, decoration: BoxDecoration(color: color, shape: BoxShape.circle))));
  }
}

class _DishEditorSheet extends StatefulWidget {
  const _DishEditorSheet({this.dish, required this.categories});
  final Dish? dish;
  final List<String> categories;
  @override
  State<_DishEditorSheet> createState() => _DishEditorSheetState();
}

class _DishEditorSheetState extends State<_DishEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _description;
  late final TextEditingController _newCategory;
  late final TextEditingController _customGst;
  late String _category;
  late String _foodType;
  late double _gst;
  late bool _available;
  late String _imageAsset;
  bool _choosePhoto = false;
  bool _newCategoryMode = false;

  static const _photos = [
    'assets/images/chicken_biryani.jpg',
    'assets/images/veg_fried_rice.jpg',
    'assets/images/paneer_butter_masala.jpg',
    'assets/images/pepper_chicken_roast.jpg',
    'assets/images/masala_dosa.jpg',
    'assets/images/crispy_chicken_burger.jpg',
  ];
  static const _availableCategories = ['Biryani & Rice', 'Main Course & Curries', 'Tiffin & Burgers', 'Starters & Sides', 'Beverages & Desserts'];

  @override
  void initState() {
    super.initState();
    final dish = widget.dish;
    _name = TextEditingController(text: dish?.name ?? '');
    _price = TextEditingController(text: dish?.price.toString() ?? '');
    _description = TextEditingController(text: dish?.description ?? '');
    _newCategory = TextEditingController();
    _customGst = TextEditingController();
    _category = dish?.category ?? 'Biryani & Rice';
    _foodType = dish?.foodType ?? 'Non-Veg';
    _gst = dish?.gst ?? 5;
    _available = dish?.available ?? true;
    _imageAsset = dish?.imageAsset ?? _photos.first;
  }

  @override
  void dispose() {
    _name.dispose(); _price.dispose(); _description.dispose(); _newCategory.dispose(); _customGst.dispose();
    super.dispose();
  }

  double get _effectiveGst => _gst == -1 ? (double.tryParse(_customGst.text) ?? 0).clamp(0, 40).toDouble() : _gst;
  String get _effectiveCategory => _newCategoryMode ? _newCategory.text.trim() : _category;

  void _save() {
    final name = _name.text.trim();
    final price = int.tryParse(_price.text.trim()) ?? 0;
    final category = _effectiveCategory;
    if (name.isEmpty || price < 1 || category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a dish name, valid price and category.')));
      return;
    }
    Navigator.pop(context, Dish(
      id: widget.dish?.id ?? 'dish-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      price: price,
      category: category,
      gst: _effectiveGst,
      foodType: _foodType,
      description: _description.text.trim(),
      orders: widget.dish?.orders ?? 0,
      imageAsset: _imageAsset,
      available: _available,
      bestseller: widget.dish?.bestseller ?? false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .92),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(23))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(padding: const EdgeInsets.fromLTRB(20, 9, 15, 13), decoration: BoxDecoration(gradient: oxroGradient, borderRadius: const BorderRadius.vertical(top: Radius.circular(23))), child: Column(children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .35), borderRadius: BorderRadius.circular(5))),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.dish == null ? 'Add Menu Item' : 'Edit Menu Item', style: oxroHeadline(size: 16, color: Colors.white)),
                const SizedBox(height: 3),
                Text('Update dish photo, pricing, GST & stock', style: oxroBody(size: 10.5, color: const Color(0xFF93C5FD))),
              ])),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close, color: OxroColors.cyanPale, size: 20)),
            ]),
          ])),
          Flexible(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), children: [
              _previewCard(),
              const SizedBox(height: 12),
              if (_choosePhoto) _photoPicker(),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 2, child: _field('Dish Name', _name, 'e.g. Chicken Dum Biryani', onChanged: (_) => setState(() {}))),
                const SizedBox(width: 9),
                Expanded(child: _field('Price (₹)', _price, '180', numeric: true, onChanged: (_) => setState(() {}))),
              ]),
              const SizedBox(height: 11),
              _field('Description & Portion', _description, 'e.g. Served with raita & salna • 500g', onChanged: (_) => setState(() {})),
              const SizedBox(height: 13),
              _categoryPicker(),
              const SizedBox(height: 13),
              _gstPicker(),
              const SizedBox(height: 13),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _fieldLabel('Dietary Type'),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: _smallChoice('Veg', _foodType == 'Veg', () => setState(() => _foodType = 'Veg'), dot: OxroColors.green)),
                    const SizedBox(width: 6),
                    Expanded(child: _smallChoice('Non-Veg', _foodType == 'Non-Veg', () => setState(() => _foodType = 'Non-Veg'), dot: OxroColors.error)),
                  ]),
                ])),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _fieldLabel('Stock Availability'),
                  const SizedBox(height: 6),
                  InkWell(onTap: () => setState(() => _available = !_available), child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9), decoration: BoxDecoration(color: _available ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(10), border: Border.all(color: _available ? const Color(0xFF86EFAC) : const Color(0xFFFECACA))), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Container(width: 7, height: 7, decoration: BoxDecoration(color: _available ? OxroColors.green : OxroColors.error, shape: BoxShape.circle)), const SizedBox(width: 5), Flexible(child: Text(_available ? 'In Stock' : 'Out of Stock', style: oxroHeadline(size: 10.5, color: _available ? OxroColors.green : OxroColors.error), overflow: TextOverflow.ellipsis))]))),
                ])),
              ]),
            ]),
          ),
          SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(16, 7, 16, 12), child: OxroGradientButton(label: widget.dish == null ? 'Add Menu Item' : 'Save Changes', onPressed: _save))),
        ]),
      ),
    );
  }

  Widget _previewCard() => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(13), border: Border.all(color: OxroColors.outline.withValues(alpha: .6))),
        child: Row(children: [
          Stack(children: [
            ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.asset(_imageAsset, width: 62, height: 62, fit: BoxFit.cover)),
            Positioned(right: 0, bottom: 0, child: InkWell(onTap: () => setState(() => _choosePhoto = !_choosePhoto), child: Container(padding: const EdgeInsets.all(5), decoration: BoxDecoration(color: OxroColors.blueBright, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white, width: 1.3)), child: const Icon(Icons.photo_camera, size: 12, color: Colors.white)))),
          ]),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [_FoodTypeIcon(isVeg: _foodType == 'Veg'), const SizedBox(width: 6), Expanded(child: Text(_name.text.trim().isEmpty ? 'New Menu Dish' : _name.text.trim(), style: oxroHeadline(size: 12.5), maxLines: 1, overflow: TextOverflow.ellipsis))]),
            const SizedBox(height: 3),
            Text('₹${int.tryParse(_price.text) ?? 0} (incl. GST ${_effectiveGst.toStringAsFixed(_effectiveGst % 1 == 0 ? 0 : 1)}%)', style: oxroHeadline(size: 11.5, color: OxroColors.blueBright)),
            const SizedBox(height: 3),
            Text('$_effectiveCategory • ${_available ? 'In Stock' : 'Out of Stock'}', style: oxroBody(size: 9.5, color: OxroColors.mutedText), maxLines: 1, overflow: TextOverflow.ellipsis),
          ])),
        ]),
      );

  Widget _photoPicker() => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(color: OxroColors.surfaceLow, borderRadius: BorderRadius.circular(11), border: Border.all(color: OxroColors.outline.withValues(alpha: .5))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Choose Dish Photo', style: oxroHeadline(size: 10.5)),
          const SizedBox(height: 7),
          SizedBox(height: 54, child: ListView.separated(scrollDirection: Axis.horizontal, itemCount: _photos.length, separatorBuilder: (_, _) => const SizedBox(width: 7), itemBuilder: (_, i) => InkWell(onTap: () => setState(() { _imageAsset = _photos[i]; _choosePhoto = false; }), child: Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: _imageAsset == _photos[i] ? OxroColors.blueBright : Colors.transparent, width: 2)), child: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset(_photos[i], width: 48, height: 48, fit: BoxFit.cover))))))
        ]),
      );

  Widget _categoryPicker() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: _fieldLabel('Menu Category')), Text(_effectiveCategory, style: oxroBody(size: 9.5, color: OxroColors.muted))]),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          ...{..._availableCategories, ...widget.categories}.map((category) => _pill(category, !_newCategoryMode && _category == category, () => setState(() { _category = category; _newCategoryMode = false; }))),
          _pill('+ New', _newCategoryMode, () => setState(() => _newCategoryMode = true), dashed: true),
        ]),
        if (_newCategoryMode) ...[const SizedBox(height: 7), _field('New Category Name', _newCategory, 'Enter new category name', onChanged: (_) => setState(() {}))],
      ]);

  Widget _gstPicker() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Expanded(child: _fieldLabel('GST Rate')), Text('Selected: ${_gst == -1 ? _effectiveGst : _gst}% ', style: oxroBody(size: 9.5, color: OxroColors.muted))]),
        const SizedBox(height: 6),
        Row(children: [0, 1, 5, 12, 18].map((v) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 4), child: _gstPill(v.toDouble(), '$v%')))).toList()..add(Expanded(child: _gstPill(-1, 'Custom')))),
        if (_gst == -1) ...[const SizedBox(height: 7), _field('Custom GST %', _customGst, 'Enter custom GST %', numeric: true, onChanged: (_) => setState(() {}))],
      ]);

  Widget _gstPill(double value, String label) => InkWell(onTap: () => setState(() => _gst = value), child: Container(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 3), decoration: BoxDecoration(gradient: _gst == value ? oxroButtonGradient : null, color: _gst == value ? null : OxroColors.surfaceLow, borderRadius: BorderRadius.circular(8), border: Border.all(color: _gst == value ? Colors.transparent : OxroColors.outline)), child: Center(child: Text(label, style: oxroHeadline(size: 9.5, color: _gst == value ? Colors.white : OxroColors.navy)))));

  Widget _smallChoice(String label, bool selected, VoidCallback onTap, {required Color dot}) => InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9), decoration: BoxDecoration(color: selected ? const Color(0xFFEFF6FF) : OxroColors.surfaceLow, borderRadius: BorderRadius.circular(9), border: Border.all(color: selected ? OxroColors.blueBright : OxroColors.outline)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)), const SizedBox(width: 5), Flexible(child: Text(label, style: oxroHeadline(size: 10, color: OxroColors.navy), overflow: TextOverflow.ellipsis))])));

  Widget _pill(String label, bool selected, VoidCallback onTap, {bool dashed = false}) => InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), decoration: BoxDecoration(color: selected ? OxroColors.navy : (dashed ? const Color(0xFFEFF6FF) : OxroColors.surfaceLow), borderRadius: BorderRadius.circular(8), border: Border.all(color: selected ? OxroColors.navy : (dashed ? OxroColors.blueBright : OxroColors.outline), style: BorderStyle.solid)), child: Text(label, style: oxroHeadline(size: 9.8, color: selected ? Colors.white : (dashed ? OxroColors.blueBright : OxroColors.navy)))));

  Widget _fieldLabel(String text) => Text(text, style: oxroHeadline(size: 10.5));
  Widget _field(String label, TextEditingController controller, String hint, {bool numeric = false, ValueChanged<String>? onChanged}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _fieldLabel(label),
        const SizedBox(height: 5),
        TextField(controller: controller, keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text, onChanged: onChanged, style: oxroBody(size: 12.5, color: OxroColors.navy, weight: FontWeight.w600), decoration: InputDecoration(hintText: hint, isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10))),
      ]);
}
