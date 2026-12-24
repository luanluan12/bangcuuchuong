import 'package:flutter/material.dart';

import 'game_motion.dart';

/// Shared header for pages and game layouts that provide their own scrolling.
class CommonHeader extends StatelessWidget {
  final VoidCallback? onBack;
  const CommonHeader({super.key, this.onBack});

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 56,
        child: Row(children: [
          const SizedBox(width: 8),
          BounceBackButton(onPressed: onBack),
        ]),
      );
}

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onBack;
  const CommonAppBar({super.key, this.onBack});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) => AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        toolbarHeight: 56,
        titleSpacing: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: CommonHeader(onBack: onBack),
      );
}
