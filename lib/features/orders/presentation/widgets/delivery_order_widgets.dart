import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DeliveryOrderColors {
  DeliveryOrderColors._();

  static const navy = Color(0xFF06163D);
  static const navyMid = Color(0xFF0B1E4F);
  static const blue = Color(0xFF1D4ED8);
  static const blueBright = Color(0xFF2563EB);
  static const cyan = Color(0xFF0EA5E9);
  static const background = Color(0xFFFBF8FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceLow = Color(0xFFF3F2FF);
  static const surfaceContainer = Color(0xFFEDEDFB);
  static const ink = Color(0xFF191B25);
  static const navyText = Color(0xFF0A2463);
  static const muted = Color(0xFF434657);
  static const mutedLight = Color(0xFF747688);
  static const border = Color(0xFFD9D9E7);
  static const green = Color(0xFF047857);
  static const greenBg = Color(0xFFE8F8EF);
  static const red = Color(0xFFB91C1C);
  static const redBg = Color(0xFFFFEEEE);
  static const amber = Color(0xFF9A5B00);
  static const amberBg = Color(0xFFFFF5DD);
}

const deliveryOrderHeaderGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    DeliveryOrderColors.navy,
    DeliveryOrderColors.navyMid,
    DeliveryOrderColors.blue,
  ],
);

const deliveryOrderButtonGradient = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [
    DeliveryOrderColors.navy,
    DeliveryOrderColors.blue,
    DeliveryOrderColors.cyan,
  ],
);

TextStyle orderHeadline({
  double size = 14,
  Color color = DeliveryOrderColors.navyText,
  FontWeight weight = FontWeight.w800,
}) => GoogleFonts.plusJakartaSans(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: 1.22,
);

TextStyle orderBody({
  double size = 12,
  Color color = DeliveryOrderColors.muted,
  FontWeight weight = FontWeight.w400,
}) => GoogleFonts.rubik(
  fontSize: size,
  color: color,
  fontWeight: weight,
  height: 1.35,
);

String orderMoney(num amount) =>
    '₹${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';

class DeliveryOrderCard extends StatelessWidget {
  const DeliveryOrderCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = const EdgeInsets.only(bottom: 12),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: DeliveryOrderColors.surface,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: DeliveryOrderColors.border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x090A2463),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

class DeliveryOrderPrimaryButton extends StatelessWidget {
  const DeliveryOrderPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 44,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: onPressed == null ? null : deliveryOrderButtonGradient,
          color: onPressed == null ? DeliveryOrderColors.border : null,
          borderRadius: BorderRadius.circular(999),
          boxShadow: onPressed == null
              ? const []
              : const [
                  BoxShadow(
                    color: Color(0x1A0A2463),
                    blurRadius: 7,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 17),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: orderHeadline(
                        size: 11.5,
                        color: Colors.white,
                        weight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return expand ? Expanded(child: button) : button;
  }
}

class DeliveryOrderSecondaryButton extends StatelessWidget {
  const DeliveryOrderSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 44,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox(
      height: height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null
            ? const SizedBox.shrink()
            : Icon(icon, size: 16),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: DeliveryOrderColors.navyText,
          backgroundColor: DeliveryOrderColors.surfaceLow,
          side: const BorderSide(color: DeliveryOrderColors.border),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: orderHeadline(size: 11.5, weight: FontWeight.w700),
        ),
      ),
    );
    return expand ? Expanded(child: button) : button;
  }
}

class DeliveryOrderStatusBadge extends StatelessWidget {
  const DeliveryOrderStatusBadge({
    super.key,
    required this.label,
    this.kind = 'neutral',
  });

  final String label;
  final String kind;

  @override
  Widget build(BuildContext context) {
    final Color foreground;
    final Color background;
    final Color border;
    switch (kind) {
      case 'success':
        foreground = DeliveryOrderColors.green;
        background = DeliveryOrderColors.greenBg;
        border = const Color(0xFFB6E9CC);
        break;
      case 'danger':
        foreground = DeliveryOrderColors.red;
        background = DeliveryOrderColors.redBg;
        border = const Color(0xFFF2C7C7);
        break;
      case 'warning':
        foreground = DeliveryOrderColors.amber;
        background = DeliveryOrderColors.amberBg;
        border = const Color(0xFFF0D89B);
        break;
      default:
        foreground = DeliveryOrderColors.blue;
        background = const Color(0xFFEAF2FF);
        border = const Color(0xFFBFDBFE);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: orderHeadline(
          size: 9.5,
          color: foreground,
          weight: FontWeight.w800,
        ),
      ),
    );
  }
}

class DeliveryOrderPageHeader extends StatelessWidget {
  const DeliveryOrderPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onBack,
    this.showBack = true,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(14, showBack ? 8 : 16, 14, 18),
    decoration: const BoxDecoration(
      gradient: deliveryOrderHeaderGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      boxShadow: [
        BoxShadow(
          color: Color(0x260A2463),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: SafeArea(
      bottom: false,
      child: Row(
        children: [
          if (showBack) ...[
            IconButton(
              tooltip: 'Back',
              onPressed: onBack ?? () => Navigator.maybePop(context),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: orderHeadline(size: 18, color: Colors.white),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: orderBody(size: 10.5, color: const Color(0xFFBFDBFE)),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    ),
  );
}

Widget deliveryOrderImage(
  String? asset, {
  double size = 48,
  BorderRadius borderRadius = const BorderRadius.all(Radius.circular(10)),
}) {
  return ClipRRect(
    borderRadius: borderRadius,
    child: Container(
      width: size,
      height: size,
      color: DeliveryOrderColors.surfaceLow,
      child: asset == null
          ? const Icon(
              Icons.restaurant_rounded,
              color: DeliveryOrderColors.blue,
              size: 24,
            )
          : Image.asset(
              asset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.restaurant_rounded,
                color: DeliveryOrderColors.blue,
                size: 24,
              ),
            ),
    ),
  );
}

void showDeliveryOrderMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 2200),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

Widget deliveryOrderMoneyRow(
  String label,
  String value, {
  bool strong = false,
  Color? valueColor,
}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: orderBody(
            size: strong ? 13 : 11.5,
            color: strong
                ? DeliveryOrderColors.navyText
                : DeliveryOrderColors.muted,
            weight: strong ? FontWeight.w800 : FontWeight.w400,
          ),
        ),
      ),
      Text(
        value,
        style: orderHeadline(
          size: strong ? 15 : 11.5,
          color: valueColor ?? DeliveryOrderColors.navyText,
          weight: strong ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
    ],
  ),
);
