// lib/core/widgets/lukeo_app_bar.dart

import 'package:flutter/material.dart';

class LukeoAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBack;

  const LukeoAppBar({
    super.key,
    required this.title,
    this.actions,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
    isDark ? const Color(0xFFF9FAFB) : const Color(0xFF111827);

    return AppBar(
      automaticallyImplyLeading: showBack,
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: textColor),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: textColor,
          fontSize: 18,
        ),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}