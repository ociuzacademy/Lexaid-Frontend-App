import 'package:flutter/material.dart';
import 'package:online_complaint_registration/core/theme/app_colors.dart';

/// Semantic colours that [ColorScheme] does not have: success / warning /
/// info, each with a soft background, plus the brand gradient.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.info,
    required this.infoSoft,
    required this.danger,
    required this.dangerSoft,
    required this.muted,
    required this.brandGradient,
  });

  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color info;
  final Color infoSoft;
  final Color danger;
  final Color dangerSoft;

  /// Secondary text (labels, captions).
  final Color muted;

  /// Used by hero headers (splash, auth, home).
  final Gradient brandGradient;

  static const StatusColors light = StatusColors(
    success: AppColors.success,
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    info: AppColors.info,
    infoSoft: AppColors.infoSoft,
    danger: AppColors.error,
    dangerSoft: AppColors.errorSoft,
    muted: AppColors.textMuted,
    brandGradient: LinearGradient(
      colors: [AppColors.primary, AppColors.primaryDeep],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  static const StatusColors dark = StatusColors(
    success: AppColors.darkSuccess,
    successSoft: AppColors.darkSuccessSoft,
    warning: AppColors.darkWarning,
    warningSoft: AppColors.darkWarningSoft,
    info: AppColors.darkInfo,
    infoSoft: AppColors.darkInfoSoft,
    danger: AppColors.darkError,
    dangerSoft: AppColors.darkErrorSoft,
    muted: AppColors.darkTextMuted,
    brandGradient: LinearGradient(
      colors: [AppColors.darkPrimarySoft, AppColors.darkBackground],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  );

  @override
  StatusColors copyWith({
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? info,
    Color? infoSoft,
    Color? danger,
    Color? dangerSoft,
    Color? muted,
    Gradient? brandGradient,
  }) =>
      StatusColors(
        success: success ?? this.success,
        successSoft: successSoft ?? this.successSoft,
        warning: warning ?? this.warning,
        warningSoft: warningSoft ?? this.warningSoft,
        info: info ?? this.info,
        infoSoft: infoSoft ?? this.infoSoft,
        danger: danger ?? this.danger,
        dangerSoft: dangerSoft ?? this.dangerSoft,
        muted: muted ?? this.muted,
        brandGradient: brandGradient ?? this.brandGradient,
      );

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return StatusColors(
      success: mix(success, other.success),
      successSoft: mix(successSoft, other.successSoft),
      warning: mix(warning, other.warning),
      warningSoft: mix(warningSoft, other.warningSoft),
      info: mix(info, other.info),
      infoSoft: mix(infoSoft, other.infoSoft),
      danger: mix(danger, other.danger),
      dangerSoft: mix(dangerSoft, other.dangerSoft),
      muted: mix(muted, other.muted),
      brandGradient:
          Gradient.lerp(brandGradient, other.brandGradient, t) ?? brandGradient,
    );
  }
}

extension StatusColorsX on BuildContext {
  /// Shortcut: `context.statusColors.success`.
  StatusColors get statusColors {
    final theme = Theme.of(this);
    return theme.extension<StatusColors>() ??
        (theme.brightness == Brightness.dark
            ? StatusColors.dark
            : StatusColors.light);
  }
}
