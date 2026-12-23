import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/menu_item.dart';

enum _DishMode { add, edit }

class AddEditDishScreen extends StatefulWidget {
  const AddEditDishScreen({
    super.key,
    required this.initialItems,
    required this.onSave,
    this.editItem,
  });

  final List<MenuItem> initialItems;
  final void Function(MenuItem item, String? originalId) onSave;
  final MenuItem? editItem;

  @override
  State<AddEditDishScreen> createState() => _AddEditDishScreenState();
}

class _AddEditDishScreenState extends State<AddEditDishScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _customGstController = TextEditingController();
  final _imagePicker = ImagePicker();

  _DishMode _mode = _DishMode.add;
  String? _editingOriginalId;
  String? _editingAsset;
  String? _editingImagePath;

  String _category = 'Non-Veg';
  bool _isAvailable = true;
  int _editingOrders = 0;
  String _gstPreset = '1';
  String? _pickedImagePath;

  static const _gstPresets = <String, String>{
    '0': '0%',
    '1': '1%',
    '5': '5%',
    '12': '12%',
    '18': '18%',
    'custom': 'Custom',
  };

  @override
  void initState() {
    super.initState();
    _priceController.addListener(_refreshPriceNote);
    _nameController.addListener(_refreshPriceNote);
    _customGstController.addListener(_refreshPriceNote);
    final edit = widget.editItem;
    if (edit != null) {
      _beginEdit(edit);
    }
  }

  @override
  void dispose() {
    _nameController.removeListener(_refreshPriceNote);
    _priceController.removeListener(_refreshPriceNote);
    _customGstController.removeListener(_refreshPriceNote);
    _nameController.dispose();
    _priceController.dispose();
    _customGstController.dispose();
    super.dispose();
  }

  void _refreshPriceNote() {
    if (mounted) setState(() {});
  }

  double? get _enteredPrice {
    final value = double.tryParse(_priceController.text.trim());
    return value != null && value > 0 ? value : null;
  }

  double get _gstPercent {
    if (_gstPreset == 'custom') {
      return double.tryParse(_customGstController.text.trim()) ?? 0;
    }
    return double.tryParse(_gstPreset) ?? 1;
  }

  String get _gstLabel {
    final value = _gstPercent;
    final formatted = value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(1);
    return '$formatted%';
  }

  String _defaultAssetFor(String category) =>
      category == 'Veg' ? 'assets/images/dashboard/dish_paneer.png' : 'assets/images/dashboard/dish_biryani.png';

  String? get _previewPath => _pickedImagePath ?? _editingImagePath;

  void _switchMode(_DishMode mode) {
    if (_mode == mode) return;
    setState(() {
      _mode = mode;
      _pickedImagePath = null;
      if (mode == _DishMode.edit && widget.initialItems.isNotEmpty) {
        _loadEditingItem(widget.initialItems.first);
      } else {
        _clearForm();
      }
    });
  }

  void _selectEditingItem(String? name) {
    if (name == null) return;
    final item = widget.initialItems.where((item) => item.name == name).firstOrNull;
    if (item == null) return;
    setState(() => _loadEditingItem(item));
  }

  void _beginEdit(MenuItem item) => _loadEditingItem(item);

  void _loadEditingItem(MenuItem item) {
    _mode = _DishMode.edit;
    _editingOriginalId = item.id.isNotEmpty ? item.id : item.name;
    _editingAsset = item.imageAsset;
    _editingImagePath = item.imagePath;

    _editingOrders = item.orders;
    _nameController.text = item.name;
    _priceController.text = _formatPrice(item.price);
    _category = item.category;
    _isAvailable = item.isAvailable;
    _setGstPercent(item.gstPercent);
  }

  void _clearForm() {
    _editingOriginalId = null;
    _editingAsset = null;
    _editingImagePath = null;
    _editingOrders = 0;
    _nameController.clear();
    _priceController.clear();
    _category = 'Non-Veg';
    _isAvailable = true;
    _gstPreset = '1';
    _customGstController.clear();
  }

  void _setGstPercent(double percent) {
    const presetValues = ['0', '1', '5', '12', '18'];
    final matched = presetValues.where((value) => double.parse(value) == percent).firstOrNull;
    if (matched != null) {
      _gstPreset = matched;
      _customGstController.clear();
    } else {
      _gstPreset = 'custom';
      _customGstController.text = percent.toString();
    }
  }

  String _formatPrice(double price) => price.toStringAsFixed(price == price.roundToDouble() ? 0 : 2);

  String _displayPrice() {
    final price = _enteredPrice;
    final priceText = price == null ? '₹0' : '₹${price.toStringAsFixed(0)}';
    return '$priceText (incl. GST $_gstLabel)';
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (!mounted || picked == null) return;
    setState(() => _pickedImagePath = picked.path);
    if (source == ImageSource.camera) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dish image captured.')));
    }
  }

  Future<void> _showImageSourceSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: OxroColors.orange),
              title: const Text('Take photo'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: OxroColors.orange),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final price = _enteredPrice!;
    final gst = _gstPreset == 'custom'
        ? double.parse(_customGstController.text.trim())
        : double.parse(_gstPreset);

    final isEdit = _mode == _DishMode.edit;
    final originalId = isEdit ? _editingOriginalId : null;
    final item = MenuItem(
      name: _nameController.text.trim(),
      price: price,
      category: _category,
      orders: isEdit ? _editingOrders : 0,
      imageAsset: isEdit ? (_editingAsset ?? _defaultAssetFor(_category)) : _defaultAssetFor(_category),
      imagePath: _previewPath,
      gstPercent: gst,
      isAvailable: _isAvailable,
    );

    widget.onSave(item, originalId);
    Navigator.of(context).pop();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter dish name';
    return null;
  }

  String? _validatePrice(String? value) {
    final price = double.tryParse(value?.trim() ?? '');
    if (price == null || price <= 0) return 'Enter a price greater than 0';
    return null;
  }

  String? _validateCustomGst(String? value) {
    if (_gstPreset != 'custom') return null;
    final percent = double.tryParse(value?.trim() ?? '');
    if (percent == null || percent < 0 || percent > 100) return 'Enter 0 to 100';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final title = _mode == _DishMode.add ? 'Add Dish' : 'Edit Dish';

    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        backgroundColor: OxroColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            children: [
              Center(child: _buildModeToggle()),
              if (_mode == _DishMode.edit) ...[
                const SizedBox(height: 18),
                _buildEditSelector(),
              ],
              const SizedBox(height: 16),
              Center(child: _buildImagePicker()),
              const SizedBox(height: 20),
              _buildLabel('Dish Name'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: _inputDecoration(hintText: 'Chicken Biryani'),
                validator: _validateName,
              ),
              const SizedBox(height: 14),
              _buildLabel('Price (₹, incl. GST)'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _inputDecoration(hintText: '180', prefixText: '₹ '),
                validator: _validatePrice,
              ),
              const SizedBox(height: 4),
              Text(
                _displayPrice(),
                style: const TextStyle(color: OxroColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              _buildLabel('Category'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: _inputDecoration(),
                items: const [
                  DropdownMenuItem(value: 'Veg', child: Text('Veg')),
                  DropdownMenuItem(value: 'Non-Veg', child: Text('Non-Veg')),
                ],
                onChanged: (value) => setState(() => _category = value ?? 'Non-Veg'),
              ),
              const SizedBox(height: 14),
              _buildLabel('GST (%)'),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                initialValue: _gstPreset,
                decoration: _inputDecoration(),
                items: [
                  for (final entry in _gstPresets.entries)
                    DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _gstPreset = value);
                },
              ),
              if (_gstPreset == 'custom') ...[
                const SizedBox(height: 10),
                TextFormField(
                  controller: _customGstController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: _inputDecoration(hintText: 'Enter GST %', suffixText: '%'),
                  validator: _validateCustomGst,
                ),
              ],
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: OxroColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: OxroColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Availability', style: TextStyle(color: OxroColors.text, fontSize: 14, fontWeight: FontWeight.w800)),
                          Text(_isAvailable ? 'Available' : 'Sold Out', style: TextStyle(color: _isAvailable ? OxroColors.green : OxroColors.red, fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: _isAvailable,
                      activeThumbColor: Colors.white,
                      activeTrackColor: OxroColors.orange,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: const Color(0xFFB9C6D3),
                      onChanged: (value) => setState(() => _isAvailable = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(height: 54, child: _buildSaveButton()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeButton('Add Dish', _DishMode.add),
          _buildModeButton('Edit Dish', _DishMode.edit),
        ],
      ),
    );
  }

  Widget _buildModeButton(String label, _DishMode mode) {
    final selected = _mode == mode;
    return InkWell(
      onTap: () => _switchMode(mode),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? OxroColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected ? const [BoxShadow(color: Color(0x1F102A43), blurRadius: 8, offset: Offset(0, 3))] : const [],
        ),
        child: Text(
          label,
          style: TextStyle(color: selected ? OxroColors.orangeDeep : OxroColors.muted, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildEditSelector() {
    return DropdownButtonFormField<String>(
      initialValue: _editingOriginalId,
      decoration: _inputDecoration(hintText: 'Select a dish'),
      items: [
        for (final item in widget.initialItems)
          DropdownMenuItem(value: item.name, child: Text(item.name)),
      ],
      onChanged: _selectEditingItem,
    );
  }

  Widget _buildImagePicker() {
    final previewPath = _previewPath;
    final image = previewPath == null
        ? AssetImage(_editingAsset ?? _defaultAssetFor(_category)) as ImageProvider
        : FileImage(File(previewPath)) as ImageProvider;

    final hasPreview = _pickedImagePath != null || _editingImagePath != null || _editingAsset != null;

    return InkWell(
      onTap: _showImageSourceSheet,
      borderRadius: BorderRadius.circular(22),
      child: CustomPaint(
        painter: _DashedBorderPainter(color: OxroColors.orange.withValues(alpha: 0.7)),
        child: Container(
          width: 150,
          height: 140,
          alignment: Alignment.center,
          child: hasPreview
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image(image: image, width: 132, height: 122, fit: BoxFit.cover),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.camera_alt_outlined, size: 42, color: OxroColors.orange),
                    SizedBox(height: 8),
                    Text('Add Photo', style: TextStyle(color: OxroColors.orangeDeep, fontSize: 12, fontWeight: FontWeight.w800)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: OxroColors.orangeGradient,
        boxShadow: const [
          BoxShadow(color: Color(0x59FF6A00), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: FilledButton(
        onPressed: _save,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: const TextStyle(color: OxroColors.text, fontSize: 12, fontWeight: FontWeight.w800),
      );

  InputDecoration _inputDecoration({String? hintText, String? prefixText, String? suffixText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: OxroColors.muted),
      prefixText: prefixText,
      prefixStyle: const TextStyle(color: OxroColors.text, fontWeight: FontWeight.w800),
      suffixText: suffixText,
      suffixStyle: const TextStyle(color: OxroColors.muted, fontWeight: FontWeight.w700),
      filled: true,
      fillColor: OxroColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: OxroColors.orange, width: 1.5),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(22)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    const dash = 7.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => oldDelegate.color != color;
}
