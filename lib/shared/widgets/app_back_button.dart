import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Back button that also works on pages opened directly from a link (web
/// refresh, shared URL), where there is no previous page to pop to: it then
/// goes to [fallbackLocation] instead.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.fallbackLocation, this.color});

  final String fallbackLocation;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      icon: Icon(Icons.arrow_back_ios_new_rounded, color: color),
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(fallbackLocation);
        }
      },
    );
  }
}
