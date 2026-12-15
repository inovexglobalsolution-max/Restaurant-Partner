import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/menu_item.dart';
import '../../data/menu_repository.dart';
import 'add_edit_dish_screen.dart';

enum _MenuFilter { all, veg, nonVeg }

class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key, this.repository = const MenuRepository()});

  final MenuRepository repository;

  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  _MenuFilter _filter = _MenuFilter.all;
  String _query = '';

  List<MenuItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await widget.repository.fetchItems();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  List<MenuItem> get _filteredItems {
    return _items.where((item) {
      final matchesFilter = switch (_filter) {
        _MenuFilter.all => true,
        _MenuFilter.veg => item.category == 'Veg',
        _MenuFilter.nonVeg => item.category == 'Non-Veg',
      };
      final query = _query.trim().toLowerCase();
      final matchesQuery = query.isEmpty || item.name.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatPrice(double price) => '₹${price.toStringAsFixed(0)}';

  Future<void> _toggleAvailability(MenuItem item) async {
    final next = item.copyWith(isAvailable: !item.isAvailable);
    setState(() {
      _items = [for (final current in _items) current.id == item.id && item.id.isNotEmpty ? next : (current.id.isEmpty && current.name == item.name ? next : current)];
    });
    if (item.id.isEmpty) return;
    final ok = await widget.repository.setAvailability(item.id, next.isAvailable);
    if (!mounted || ok) return;
    setState(() {
      _items = [for (final current in _items) current.id == item.id ? item : current];
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not update availability on the server.')));
  }

  void _openAddEditDish() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditDishScreen(
          initialItems: List<MenuItem>.from(_items),
          onSave: _saveDish,
        ),
      ),
    );
  }

  Future<void> _saveDish(MenuItem savedItem, String? originalId) async {
    if (originalId == null) {
      final created = await widget.repository.create(savedItem);
      if (!mounted) return;
      if (created == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not add dish on the server.')));
        return;
      }
      setState(() => _items = [..._items, created]);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dish added to your menu.')));
      return;
    }
    final updated = savedItem.id.isNotEmpty ? await widget.repository.update(savedItem) : null;
    if (!mounted) return;
    if (updated == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not update dish on the server.')));
      return;
    }
    setState(() {
      _items = [for (final item in _items) item.id == updated.id ? updated : item];
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dish updated.')));
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;

    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        backgroundColor: OxroColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Manage Menu',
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
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                children: [
                  _buildSearchField(),
                  const SizedBox(height: 12),
                  _buildFilters(),
                  const SizedBox(height: 14),
                  if (_loading)
                    const Padding(padding: EdgeInsets.only(top: 40), child: Center(child: CircularProgressIndicator()))
                  else if (visibleItems.isEmpty)
                    _buildEmptyState()
                  else
                    for (final item in visibleItems) ...[
                      _MenuCard(
                        item: item,
                        price: _formatPrice(item.price),
                        onToggleAvailability: () => _toggleAvailability(item),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: OxroColors.orangeGradient,
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x59FF6A00),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: FilledButton.icon(
                    onPressed: _openAddEditDish,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Add Dish',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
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

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search dishes...',
        hintStyle: const TextStyle(color: OxroColors.muted),
        prefixIcon: const Icon(Icons.search_rounded, color: OxroColors.muted),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.clear_rounded, color: OxroColors.muted),
              ),
        filled: true,
        fillColor: OxroColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: OxroColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: OxroColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: OxroColors.orange, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return Row(
      children: [
        _FilterChip(label: 'All', selected: _filter == _MenuFilter.all, onTap: () => setState(() => _filter = _MenuFilter.all)),
        const SizedBox(width: 8),
        _FilterChip(label: 'Veg', selected: _filter == _MenuFilter.veg, onTap: () => setState(() => _filter = _MenuFilter.veg)),
        const SizedBox(width: 8),
        _FilterChip(label: 'Non-Veg', selected: _filter == _MenuFilter.nonVeg, onTap: () => setState(() => _filter = _MenuFilter.nonVeg)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 48),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: OxroColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.search_off_rounded, size: 42, color: OxroColors.muted),
          const SizedBox(height: 12),
          const Text(
            'No dishes found',
            style: TextStyle(
              color: OxroColors.text,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try another search or category.',
            textAlign: TextAlign.center,
            style: TextStyle(color: OxroColors.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? OxroColors.orange : OxroColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? OxroColors.orange : OxroColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : OxroColors.text,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.item,
    required this.price,
    required this.onToggleAvailability,
  });

  final MenuItem item;
  final String price;
  final VoidCallback onToggleAvailability;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: item.isAvailable ? 1 : 0.62,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: OxroColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: OxroColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: item.imagePath == null
                  ? Image.asset(
                      item.imageAsset,
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    )
                  : Image.file(
                      File(item.imagePath!),
                      width: 88,
                      height: 88,
                      fit: BoxFit.cover,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: OxroColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    price,
                    style: const TextStyle(
                      color: OxroColors.orangeDeep,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _CategoryBadge(category: item.category),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '${item.orders} orders',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: OxroColors.muted, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Switch.adaptive(
                  value: item.isAvailable,
                  activeThumbColor: Colors.white,
                  activeTrackColor: OxroColors.orange,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFFB9C6D3),
                  onChanged: (_) => onToggleAvailability(),
                ),
                Text(
                  item.isAvailable ? 'Available' : 'Sold Out',
                  style: TextStyle(
                    color: item.isAvailable ? OxroColors.green : OxroColors.red,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final isVeg = category == 'Veg';
    final color = isVeg ? OxroColors.green : OxroColors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            category,
            style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
