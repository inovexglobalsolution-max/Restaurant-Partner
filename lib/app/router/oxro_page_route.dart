import 'package:flutter/material.dart';

class OxroPageRoute<T> extends PageRouteBuilder<T> {
  OxroPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        transitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offset =
              Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: offset, child: child),
          );
        },
      );
}

void pushScreen(BuildContext context, Widget screen) {
  Navigator.of(context).push(OxroPageRoute(builder: (_) => screen));
}

void replaceScreen(BuildContext context, Widget screen) {
  Navigator.of(context).pushReplacement(OxroPageRoute(builder: (_) => screen));
}

void replaceAllWith(BuildContext context, Widget screen) {
  Navigator.of(
    context,
  ).pushAndRemoveUntil(OxroPageRoute(builder: (_) => screen), (route) => false);
}
