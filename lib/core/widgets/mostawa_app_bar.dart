import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/mostawa_theme_extension.dart';
import 'mostawa_icon.dart';

/// Standard Mostawa sub-screen AppBar with chevron back icon and bold navy title.
class MostawaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MostawaAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.actions,
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(58);

  @override
  Widget build(BuildContext context) {
    final ext = context.mostawaTheme;

    return AppBar(
      automaticallyImplyLeading: false,
      leadingWidth: showBack ? 48 : null,
      leading: showBack
          ? IconButton(
              icon: MostawaIcon(
                MostawaIcons.chevronBack,
                size: 19,
                color: ext.headingColor,
                matchTextDirection: true,
              ),
              onPressed: onBack ??
                  () {
                    if (context.canPop()) {
                      context.pop();
                    }
                  },
            )
          : null,
      titleSpacing: showBack ? 0 : 20,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ext.headingColor,
        ),
      ),
      actions: actions,
    );
  }
}
