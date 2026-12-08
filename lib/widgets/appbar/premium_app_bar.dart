import 'package:flutter/material.dart';

class PremiumAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final String title;

  final VoidCallback? onMenuTap;

  final List<Widget>? actions;

  final bool showBackButton;

  const PremiumAppBar({
    super.key,
    required this.title,
    this.onMenuTap,
    this.actions,
    this.showBackButton = false,
  });

  @override
  Widget build(BuildContext context) {

    return Container(

      decoration: BoxDecoration(

        color: Colors.white,

        boxShadow: [

          BoxShadow(

            color:
                Colors.black.withOpacity(
              0.04,
            ),

            blurRadius: 18,

            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: SafeArea(

        bottom: false,

        child: SizedBox(

          height: preferredSize.height,

          child: Padding(

            padding:
                const EdgeInsets.symmetric(
              horizontal: 16,
            ),

            child: Row(

              children: [

                // =========================
                // LEFT BUTTON
                // =========================

                if (showBackButton)

                  GestureDetector(

                    onTap: () {

                      Navigator.pop(
                        context,
                      );
                    },

                    child: buildIconContainer(
                      icon:
                          Icons.arrow_back_ios_new_rounded,
                    ),
                  )

                else

                  GestureDetector(

                    onTap:
                        onMenuTap,

                    child: buildIconContainer(
                      icon: Icons.menu_rounded,
                    ),
                  ),

                const SizedBox(
                  width: 18
                ),

                // =========================
                // TITLE
                // =========================

                Expanded(

                  child: Text(

                    title,

                    maxLines: 1,

                    overflow:
                        TextOverflow.ellipsis,

                    style:
                        const TextStyle(

                      fontSize: 22,

                      fontWeight:
                          FontWeight.bold,

                      color:
                          Color(0xFF1E3A8A),
                    ),
                  ),
                ),

                // =========================
                // ACTIONS
                // =========================

                if (actions != null)

                  ...actions!,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildIconContainer({
    required IconData icon,
  }) {

    return Container(

      width: 46,
      height: 46,

      decoration: BoxDecoration(

        color:
            const Color(0xFFF1F5F9),

        borderRadius:
            BorderRadius.circular(16),
      ),

      child: Icon(

        icon,

        size: 22,

        color:
            const Color(0xFF0F172A),
      ),
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(72);
}