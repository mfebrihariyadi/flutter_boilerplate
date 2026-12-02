import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/color_constant.dart';

/// AppBar bergradien warna primary dengan tombol kembali dan subjudul opsional.
class AppHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const AppHeaderBar({
    super.key,
    required this.title,
    required this.onBack,
    this.subtitle,
    this.backTooltip = 'Kembali',
    this.actions = const [],
    this.toolbarHeight = 76,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final String backTooltip;
  final List<Widget> actions;
  final double toolbarHeight;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight + 20);

  static LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.lerp(ColorConstant.primary, Colors.black, .22)!,
      Color.lerp(ColorConstant.primary, Colors.white, .10)!,
    ],
  );

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
    child: AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      clipBehavior: Clip.antiAlias,
      flexibleSpace: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: const SizedBox.expand(),
      ),
      toolbarHeight: toolbarHeight,
      leadingWidth: 68,
      leading: Center(
        child: IconButton.filledTonal(
          tooltip: backTooltip,
          onPressed: onBack,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: .15),
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white54,
            minimumSize: const Size(48, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.chevron_left),
        ),
      ),
      titleSpacing: 0,
      centerTitle: false,
      title: Column(
        crossAxisAlignment: .start,
        children: [
          Text(
            title,
            maxLines: 2,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          if (subtitle != null)
            Text(subtitle!, maxLines: 1, style: const TextStyle(fontSize: 10)),
        ],
      ),
      actions: [...actions, if (actions.isNotEmpty) const SizedBox(width: 12)],
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(20),
        child: SizedBox(height: 20),
      ),
    ),
  );
}
