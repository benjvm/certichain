import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_sizes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/certichain_logo.dart';

class AuthBrand extends StatelessWidget {
  const AuthBrand({super.key});
  @override
  Widget build(BuildContext context) =>
      const Align(alignment: Alignment.centerLeft, child: BrandSignature());
}

class AuthLayout extends StatelessWidget {
  const AuthLayout({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 900;
      return Row(
        children: [
          if (wide)
            const Expanded(
              child: ColoredBox(
                color: AppColors.brandPrimaryDark,
                child: CustomPaint(
                  painter: Engraving(),
                  child: Center(child: Seal(size: 190)),
                ),
              ),
            ),
          Expanded(
            flex: wide ? 2 : 1,
            child: Align(
              alignment: wide ? Alignment.center : Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.formWidth),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    24,
                    box.maxHeight > 700 ? 48 : 20,
                    24,
                    AppSpacing.section,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
