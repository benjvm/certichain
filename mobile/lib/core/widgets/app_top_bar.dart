import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_icons.dart';
import '../../app/theme/app_sizes.dart';
import 'certichain_logo.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    this.title,
    this.onBack,
    this.onRefresh,
    this.textScale = 1,
    super.key,
  });
  final String? title;
  final VoidCallback? onBack;
  final VoidCallback? onRefresh;
  final double textScale;
  @override
  Size get preferredSize =>
      Size.fromHeight(AppSizes.topBar * textScale.clamp(1, 2));
  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.contentWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              if (onBack != null)
                IconButton(
                  tooltip: 'Volver',
                  onPressed: onBack,
                  icon: const Icon(AppIcons.back, size: 22),
                ),
              Expanded(
                child: title == null
                    ? const Padding(
                        padding: EdgeInsets.only(left: 12),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: BrandSignature(compact: true),
                        ),
                      )
                    : Semantics(
                        header: true,
                        child: Text(
                          title!,
                          style: Theme.of(context).appBarTheme.titleTextStyle,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
              ),
              if (onRefresh != null)
                IconButton(
                  tooltip: 'Actualizar datos',
                  onPressed: onRefresh,
                  icon: const Icon(
                    AppIcons.refresh,
                    color: AppColors.brandPrimary,
                  ),
                ),
              if (onRefresh == null && onBack != null)
                const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    ),
  );
}
