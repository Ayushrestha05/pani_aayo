import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic status colors aligned with `.stitch/DESIGN.md` (WCAG AA >= 4.5:1)
/// for both Dark and Light modes.
class PaniSemanticColors extends ThemeExtension<PaniSemanticColors> {
  const PaniSemanticColors({
    required this.waterFlowing,
    required this.onWaterFlowing,
    required this.dryTap,
    required this.onDryTap,
    required this.dryTapBorder,
    required this.disruptionWarning,
    required this.onDisruptionWarning,
    required this.verifiedBadge,
    required this.onVerifiedBadge,
    required this.primaryLight,
    required this.primaryMuted,
    required this.onPrimaryMuted,
  });

  final Color waterFlowing;
  final Color onWaterFlowing;
  final Color dryTap;
  final Color onDryTap;
  final Color dryTapBorder;
  final Color disruptionWarning;
  final Color onDisruptionWarning;
  final Color verifiedBadge;
  final Color onVerifiedBadge;
  final Color primaryLight;
  final Color primaryMuted;
  final Color onPrimaryMuted;

  static const _dark = PaniSemanticColors(
    waterFlowing: Color(0xFF0B6E99),
    onWaterFlowing: Color(0xFFFFFFFF),
    dryTap: Color(0xFF2B1416),
    onDryTap: Color(0xFFFCA5A5),
    dryTapBorder: Color(0xFF7F292E),
    disruptionWarning: Color(0xFF2E2208),
    onDisruptionWarning: Color(0xFFFCD34D),
    verifiedBadge: Color(0xFF0D3324),
    onVerifiedBadge: Color(0xFF86EFAC),
    primaryLight: Color(0xFF389FD0),
    primaryMuted: Color(0xFF122B38),
    onPrimaryMuted: Color(0xFFBAE6FD),
  );

  static const _light = PaniSemanticColors(
    waterFlowing: Color(0xFF0B6E99),
    onWaterFlowing: Color(0xFFFFFFFF),
    dryTap: Color(0xFFFEE2E2),
    onDryTap: Color(0xFF991B1B),
    dryTapBorder: Color(0xFFFCA5A5),
    disruptionWarning: Color(0xFFFEF3C7),
    onDisruptionWarning: Color(0xFF92400E),
    verifiedBadge: Color(0xFFDCFCE7),
    onVerifiedBadge: Color(0xFF166534),
    primaryLight: Color(0xFF0B6E99),
    primaryMuted: Color(0xFFE0F2FE),
    onPrimaryMuted: Color(0xFF07587F),
  );

  factory PaniSemanticColors.fromScheme(ColorScheme scheme) {
    final base = scheme.brightness == Brightness.dark ? _dark : _light;
    return PaniSemanticColors(
      waterFlowing: base.waterFlowing.harmonizeWith(scheme.primary),
      onWaterFlowing: base.onWaterFlowing,
      dryTap: base.dryTap,
      onDryTap: base.onDryTap,
      dryTapBorder: base.dryTapBorder,
      disruptionWarning: base.disruptionWarning,
      onDisruptionWarning: base.onDisruptionWarning,
      verifiedBadge: base.verifiedBadge,
      onVerifiedBadge: base.onVerifiedBadge,
      primaryLight: base.primaryLight.harmonizeWith(scheme.primary),
      primaryMuted: base.primaryMuted,
      onPrimaryMuted: base.onPrimaryMuted,
    );
  }

  @override
  PaniSemanticColors copyWith({
    Color? waterFlowing,
    Color? onWaterFlowing,
    Color? dryTap,
    Color? onDryTap,
    Color? dryTapBorder,
    Color? disruptionWarning,
    Color? onDisruptionWarning,
    Color? verifiedBadge,
    Color? onVerifiedBadge,
    Color? primaryLight,
    Color? primaryMuted,
    Color? onPrimaryMuted,
  }) => PaniSemanticColors(
    waterFlowing: waterFlowing ?? this.waterFlowing,
    onWaterFlowing: onWaterFlowing ?? this.onWaterFlowing,
    dryTap: dryTap ?? this.dryTap,
    onDryTap: onDryTap ?? this.onDryTap,
    dryTapBorder: dryTapBorder ?? this.dryTapBorder,
    disruptionWarning: disruptionWarning ?? this.disruptionWarning,
    onDisruptionWarning: onDisruptionWarning ?? this.onDisruptionWarning,
    verifiedBadge: verifiedBadge ?? this.verifiedBadge,
    onVerifiedBadge: onVerifiedBadge ?? this.onVerifiedBadge,
    primaryLight: primaryLight ?? this.primaryLight,
    primaryMuted: primaryMuted ?? this.primaryMuted,
    onPrimaryMuted: onPrimaryMuted ?? this.onPrimaryMuted,
  );

  @override
  PaniSemanticColors lerp(PaniSemanticColors? other, double t) {
    if (other == null) return this;
    return PaniSemanticColors(
      waterFlowing: Color.lerp(waterFlowing, other.waterFlowing, t)!,
      onWaterFlowing: Color.lerp(onWaterFlowing, other.onWaterFlowing, t)!,
      dryTap: Color.lerp(dryTap, other.dryTap, t)!,
      onDryTap: Color.lerp(onDryTap, other.onDryTap, t)!,
      dryTapBorder: Color.lerp(dryTapBorder, other.dryTapBorder, t)!,
      disruptionWarning: Color.lerp(
        disruptionWarning,
        other.disruptionWarning,
        t,
      )!,
      onDisruptionWarning: Color.lerp(
        onDisruptionWarning,
        other.onDisruptionWarning,
        t,
      )!,
      verifiedBadge: Color.lerp(verifiedBadge, other.verifiedBadge, t)!,
      onVerifiedBadge: Color.lerp(onVerifiedBadge, other.onVerifiedBadge, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryMuted: Color.lerp(primaryMuted, other.primaryMuted, t)!,
      onPrimaryMuted: Color.lerp(onPrimaryMuted, other.onPrimaryMuted, t)!,
    );
  }
}

extension PaniSemanticColorsX on ThemeData {
  PaniSemanticColors get pani =>
      extension<PaniSemanticColors>() ??
      (brightness == Brightness.dark
          ? PaniSemanticColors._dark
          : PaniSemanticColors._light);
}
