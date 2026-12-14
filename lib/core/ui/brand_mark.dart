import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/constants/app_spacing.dart';

/// The app logo: a civic building icon in a rounded tile.
/// [inverted] draws it on a translucent tile for gradient headers.
class BrandMark extends StatelessWidget {
  const BrandMark({
    this.size = AppSpacing.brandMark,
    this.inverted = false,
    super.key,
  });

  static const double _iconRatio = 0.5;
  static const double _cornerRatio = 0.28;
  static const double _invertedFill = 0.14;
  static const double _invertedBorder = 0.28;

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: inverted
            ? colors.onPrimary.withValues(alpha: _invertedFill)
            : colors.primary,
        borderRadius: BorderRadius.circular(size * _cornerRatio),
        border: inverted
            ? Border.all(
                color: colors.onPrimary.withValues(alpha: _invertedBorder),
              )
            : null,
      ),
      child: Icon(
        Icons.account_balance_rounded,
        size: size * _iconRatio,
        color: colors.onPrimary,
      ),
    );
  }
}
