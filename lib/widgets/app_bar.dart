import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class StyleSphereAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final List<Widget>? actions;
  final bool showBack;

  const StyleSphereAppBar({
    super.key,
    this.actions,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryBg,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: showBack,
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios,
                  color: AppColors.textPrimary, size: 18),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: Text(
        'STYLESPHERE',
        style: GoogleFonts.cormorantGaramond(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: 4,
        ),
      ),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
