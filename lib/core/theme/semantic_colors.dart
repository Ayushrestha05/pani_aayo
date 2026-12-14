import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// Semantic status colors, harmonized with the active scheme.
class PaniSemanticColors extends ThemeExtension<PaniSemanticColors> {
  const PaniSemanticColors({
    required this.waterFlowing,
    required this.dryTap,
    required this.disruptionWarning,
    required this.verifiedBadge,
  });

  final Color waterFlowing;
  final Color dryTap;
  final Color disruptionWarning;
  final Color verifiedBadge;

  static const _base = PaniSemanticColors(
    waterFlowing: Color(0xFF0B6E99),
    dryTap: Color(0xFFB3261E),
    disruptionWarning: Color(0xFF8A6100),
    verifiedBadge: Color(0xFF146C2E),
  );

  factory PaniSemanticColors.fromScheme(ColorScheme scheme) {
    return PaniSemanticColors(
      waterFlowing: _base.waterFlowing.harmonizeWith(scheme.primary),
      dryTap: _base.dryTap.harmonizeWith(scheme.error),
      disruptionWarning: _base.disruptionWarning.harmonizeWith(scheme.tertiary),
      verifiedBadge: _base.verifiedBadge.harmonizeWith(scheme.primary),
    );
  }

  @override
  PaniSemanticColors copyWith({
    Color? waterFlowing,
    Color? dryTap,
    Color? disruptionWarning,
    Color? verifiedBadge,
  }) => PaniSemanticColors(
    waterFlowing: waterFlowing ?? this.waterFlowing,
    dryTap: dryTap ?? this.dryTap,
    disruptionWarning: disruptionWarning ?? this.disruptionWarning,
    verifiedBadge: verifiedBadge ?? this.verifiedBadge,
  );

  @override
  PaniSemanticColors lerp(PaniSemanticColors? other, double t) {
    if (other == null) return this;
    return PaniSemanticColors(
      waterFlowing: Color.lerp(waterFlowing, other.waterFlowing, t)!,
      dryTap: Color.lerp(dryTap, other.dryTap, t)!,
      disruptionWarning: Color.lerp(
        disruptionWarning,
        other.disruptionWarning,
        t,
      )!,
      verifiedBadge: Color.lerp(verifiedBadge, other.verifiedBadge, t)!,
    );
  }
}

extension PaniSemanticColorsX on ThemeData {
  PaniSemanticColors get pani =>
      extension<PaniSemanticColors>() ?? PaniSemanticColors._base;
}
