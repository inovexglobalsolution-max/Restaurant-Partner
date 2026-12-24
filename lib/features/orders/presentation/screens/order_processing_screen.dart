import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../data/order_models.dart';

class OrderProcessingScreen extends StatefulWidget {
  const OrderProcessingScreen({
    super.key,
    required this.order,
    this.onStageChanged,
  });

  final PartnerOrder order;
  final ValueChanged<PartnerOrder>? onStageChanged;

  @override
  State<OrderProcessingScreen> createState() => _OrderProcessingScreenState();
}

class _OrderProcessingScreenState extends State<OrderProcessingScreen> {
  late OrderStage _stage = widget.order.stage;

  String _formatAmount(double value) => '₹${value.toStringAsFixed(0)}';

  String _formatTime(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    final suffix = time.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }

  String get _buttonLabel => _stage == OrderStage.handedToRider
      ? 'Order Completed'
      : 'Update Status';

  IconData get _buttonIcon => _stage == OrderStage.handedToRider
      ? Icons.check_circle_rounded
      : Icons.arrow_forward_rounded;

  void _advanceStage() {
    final next = nextStage(_stage);
    if (next == null) return;
    final completes = next == OrderStage.handedToRider;
    final updated = widget.order.copyWith(
      stage: next,
      status: completes ? OrderStatus.delivered : OrderStatus.preparing,
    );
    setState(() => _stage = next);
    widget.onStageChanged?.call(updated);
    if (completes) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final heroImage = order.items.isEmpty
        ? null
        : order.items
            .firstWhere(
              (item) => item.imageAsset != null,
              orElse: () => order.items.first,
            )
            .imageAsset;

    return Scaffold(
      backgroundColor: OxroColors.pageBg,
      appBar: AppBar(
        backgroundColor: OxroColors.navyDark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Order #${order.id}',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHero(heroImage),
                    const SizedBox(height: 14),
                    _buildCustomerRow(order),
                    const SizedBox(height: 14),
                    _buildItemsCard(order),
                    const SizedBox(height: 14),
                    _buildTimeline(),
                  ],
                ),
              ),
            ),
            _buildUpdateButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(String? heroImage) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        height: 180,
        width: double.infinity,
        child: heroImage != null
            ? Image.asset(heroImage, fit: BoxFit.cover)
            : Container(
                color: OxroColors.navyDark,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.restaurant_rounded,
                  size: 56,
                  color: OxroColors.orangeLight,
                ),
              ),
      ),
    );
  }

  Widget _buildCustomerRow(PartnerOrder order) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OxroColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: OxroColors.pageBg,
            child: Icon(Icons.person_rounded, color: OxroColors.muted),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: OxroColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${order.customerPhone} • ${_formatTime(order.placedAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: OxroColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.payments_rounded, size: 16, color: OxroColors.muted),
          const SizedBox(width: 5),
          Text(
            order.paymentMethod,
            style: const TextStyle(color: OxroColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard(PartnerOrder order) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OxroColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ITEMS',
            style: TextStyle(
              color: OxroColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: OxroColors.text,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${item.quantity} x ${_formatAmount(item.unitPrice)}',
                    style: const TextStyle(
                      color: OxroColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    _formatAmount(item.lineTotal),
                    style: const TextStyle(
                      color: OxroColors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(height: 18, color: OxroColors.border),
          Row(
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  color: OxroColors.navyDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                _formatAmount(order.total),
                style: const TextStyle(
                  color: OxroColors.orangeDeep,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final stageIndex = _stage.index;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: OxroColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OxroColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ORDER PROGRESS',
            style: TextStyle(
              color: OxroColors.muted,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < orderStageLabels.length; i++)
            _buildTimelineRow(
              index: i,
              label: orderStageLabels[i],
              completed: i <= stageIndex,
              isNext: i == stageIndex + 1,
              isLast: i == orderStageLabels.length - 1,
            ),
        ],
      ),
    );
  }

  Widget _buildTimelineRow({
    required int index,
    required String label,
    required bool completed,
    required bool isNext,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: completed
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [OxroColors.orangeBright, OxroColors.orangeDeep],
                        )
                      : null,
                  color: completed ? null : OxroColors.pageBg,
                  border: completed
                      ? null
                      : Border.all(
                          color: isNext ? OxroColors.orange : OxroColors.border,
                          width: isNext ? 2 : 1.5,
                        ),
                ),
                child: Icon(
                  completed ? Icons.check_rounded : Icons.circle_outlined,
                  size: completed ? 17 : 12,
                  color: completed
                      ? Colors.white
                      : (isNext ? OxroColors.orange : OxroColors.muted),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2.5,
                    color: completed ? OxroColors.orange : OxroColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 5, bottom: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: completed || isNext ? OxroColors.text : OxroColors.muted,
                    fontSize: 14,
                    fontWeight: completed
                        ? FontWeight.w800
                        : (isNext ? FontWeight.w700 : FontWeight.w600),
                  ),
                ),
                Text(
                  completed ? 'Done' : (isNext ? 'Up Next' : 'Pending'),
                  style: TextStyle(
                    color: isNext ? OxroColors.orange : OxroColors.muted,
                    fontSize: 10,
                    fontWeight: isNext ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton() {
    final completed = _stage == OrderStage.handedToRider;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: OxroColors.surface,
        border: Border(top: BorderSide(color: OxroColors.border)),
      ),
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: completed ? null : OxroColors.orangeGradient,
            color: completed ? OxroColors.pageBg : null,
            boxShadow: completed
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x55FF6A00),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: completed ? null : _advanceStage,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _buttonIcon,
                    size: 20,
                    color: completed ? OxroColors.muted : Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _buttonLabel,
                    style: TextStyle(
                      color: completed ? OxroColors.muted : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
