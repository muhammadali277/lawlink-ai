import 'package:flutter/material.dart';

class ResponsiveDashboardWrapper
    extends StatelessWidget {

  final Widget child;

  const ResponsiveDashboardWrapper({

    super.key,

    required this.child,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final width =
        MediaQuery.of(context)
            .size
            .width;

    double maxWidth = 1200;

    double horizontalPadding = 16;

    // =========================
    // TABLET
    // =========================

    if (width > 700) {

      horizontalPadding = 24;
    }

    // =========================
    // DESKTOP
    // =========================

    if (width > 1100) {

      horizontalPadding = 32;
    }

    return Center(

      child: Container(

        constraints:
            BoxConstraints(
          maxWidth: maxWidth,
        ),

        padding:
            EdgeInsets.symmetric(
          horizontal:
              horizontalPadding,
          vertical: 20,
        ),

        child: child,
      ),
    );
  }
}