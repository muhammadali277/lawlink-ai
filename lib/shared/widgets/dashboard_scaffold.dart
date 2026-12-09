import 'package:flutter/material.dart';

import 'package:lawlink/shared/widgets/navigation/app_drawer.dart';
import 'package:lawlink/shared/widgets/premium_app_bar.dart';

class DashboardScaffold extends StatelessWidget {

  final Widget child;

  final String title;

  final String currentRoute;

  final String role;

  final bool showBackButton;

  final List<Widget>? actions;

  final FloatingActionButton? floatingActionButton;

  const DashboardScaffold({
    super.key,
    required this.child,
    required this.title,
    required this.currentRoute,
    required this.role,
    this.showBackButton = false,
    this.actions,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFF4F7FB),

      drawer: AppDrawer(

        currentRoute:
            currentRoute,

        role: role,
      ),

      appBar: PreferredSize(

        preferredSize:
            const Size.fromHeight(72),

        child: Builder(

          builder: (context) {

            return PremiumAppBar(

              title: title,

              showBackButton:
                  showBackButton,

              actions: actions,

              onMenuTap: () {

                Scaffold.of(context)
                    .openDrawer();
              },
            );
          },
        ),
      ),

      floatingActionButton:
          floatingActionButton,

      body: SafeArea(

        top: false,

        child: child,
      ),
    );
  }
}