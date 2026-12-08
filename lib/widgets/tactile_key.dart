import 'package:dartnative/dartnative.dart';

import '../theme/calculator_theme.dart';

enum TactileKeyKind { digit, utility, operatorKey, equals }

enum AdjacentGlowEdge { none, right, bottom }

/// Clean circular calculator button matching the reference screenshot:
/// - Crisp top-lit gradient rim border (outer ring + 1.3px inset)
/// - Exact matte/warm background fill with subtle centered operator tint
/// - Zero outer drop shadow and zero inner shadow
class TactileKey extends StatefulWidget {
  final String? label;
  final IconData? icon;
  final double diameter;
  final TactileKeyKind kind;
  final CalculatorTheme theme;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final AdjacentGlowEdge adjacentSpill;
  final bool isHighlighted;
  final String? subLabel;
  final bool showSubLabel;

  const TactileKey({
    super.key,
    this.label,
    this.icon,
    required this.diameter,
    required this.kind,
    required this.theme,
    required this.onTap,
    this.onLongPress,
    this.adjacentSpill = AdjacentGlowEdge.none,
    this.isHighlighted = false,
    this.subLabel,
    this.showSubLabel = false,
  });

  @override
  State<TactileKey> createState() => _TactileKeyState();
}

class _TactileKeyState extends State<TactileKey> {
  bool _pressed = false;

  void _handleTapDown(TapDownDetails _) {
    setState(() => _pressed = true);
    switch (widget.kind) {
      case TactileKeyKind.digit:
        HapticFeedback.selectionClick();
        break;
      case TactileKeyKind.utility:
      case TactileKeyKind.operatorKey:
      case TactileKeyKind.equals:
        HapticFeedback.mediumImpact();
        break;
    }
  }

  void _handleTapUp(TapUpDetails _) {
    setState(() => _pressed = false);
  }

  void _handleTapCancel() {
    if (_pressed) {
      setState(() => _pressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final diameter = widget.diameter;
    final isEquals = widget.kind == TactileKeyKind.equals;
    final isOp = widget.kind == TactileKeyKind.operatorKey;
    final isUtil = widget.kind == TactileKeyKind.utility;
    const double borderWidth = 1.35;
    final double innerDiameter = diameter - (borderWidth * 2);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (_pressed) {
                setState(() => _pressed = false);
              }
              HapticFeedback.mediumImpact();
              widget.onLongPress!();
            },
      child: AnimatedScale(
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        // Outer gradient border ring — NO outer shadow, NO inner shadow.
        child: Container(
          width: diameter,
          height: diameter,
          padding: const EdgeInsets.all(borderWidth),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _buildBorderGradient(t, isEquals, isOp),
          ),
          child: ClipOval(
            child: SizedBox(
              width: innerDiameter,
              height: innerDiameter,
              child: Stack(
                children: [
                  // 1. Exact matching button background fill.
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: _buildFillGradient(t, isEquals, isOp),
                      ),
                    ),
                  ),

                  // 1b. Seamless curved top-only white sheen using an inverted
                  // off-center RadialGradient (center shifted down to y=+0.45):
                  // 0% transparent across the bottom/middle/sides, smoothly
                  // curving along the upper arc with zero hard edges or banding.
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: const Alignment(0.0, 0.45),
                          radius: 0.725,
                          colors: isEquals
                              ? const [
                                  Color(0x00FFFFFF),
                                  Color(0x00FFFFFF),
                                  Color(0x09FFFFFF),
                                  Color(0x18FFFFFF),
                                  Color(0x28FFFFFF),
                                ]
                              : const [
                                  Color(0x00FFFFFF),
                                  Color(0x00FFFFFF),
                                  Color(0x06FFFFFF),
                                  Color(0x12FFFFFF),
                                  Color(0x20FFFFFF),
                                ],
                          stops: const [0.0, 0.82, 0.88, 0.94, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // 1c. Subtle bottom curved white bounce highlight (hugging
                  // only the lower rim, fading smoothly upward).
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: const Alignment(0.0, -0.45),
                          radius: 0.725,
                          colors: isEquals
                              ? const [
                                  Color(0x00FFFFFF),
                                  Color(0x00FFFFFF),
                                  Color(0x07FFFFFF),
                                  Color(0x12FFFFFF),
                                  Color(0x20FFFFFF),
                                ]
                              : const [
                                  Color(0x00FFFFFF),
                                  Color(0x00FFFFFF),
                                  Color(0x05FFFFFF),
                                  Color(0x0DFFFFFF),
                                  Color(0x18FFFFFF),
                                ],
                          stops: const [0.0, 0.885, 0.925, 0.965, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // 2. Subtle warm centered glow inside operator keys only.
                  if (isOp)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(0.0, 0.15),
                            radius: 0.72,
                            colors: [t.opCenterGlow, const Color(0x00000000)],
                          ),
                        ),
                      ),
                    ),

                  // 3. Subtle edge light spill from `=` onto adjacent `⌫` and `+`.
                  if (widget.adjacentSpill == AdjacentGlowEdge.right)
                    Positioned(
                      right: -innerDiameter * 0.12,
                      top: innerDiameter * 0.12,
                      bottom: innerDiameter * 0.12,
                      width: innerDiameter * 0.45,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(0.85, 0.0),
                            radius: 0.9,
                            colors: [
                              t.equalsSpillColor,
                              const Color(0x00000000),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (widget.adjacentSpill == AdjacentGlowEdge.bottom)
                    Positioned(
                      left: innerDiameter * 0.14,
                      right: innerDiameter * 0.14,
                      bottom: -innerDiameter * 0.12,
                      height: innerDiameter * 0.42,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(0.0, 0.85),
                            radius: 0.9,
                            colors: [
                              t.equalsSpillColor,
                              const Color(0x00000000),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // 4. Crisp press feedback tint.
                  if (_pressed || widget.isHighlighted)
                    Positioned.fill(
                      child: Container(
                        color: isEquals
                            ? const Color(0x22FFFFFF)
                            : const Color(0x16FFFFFF),
                      ),
                    ),

                  // 5. Explicit positioned label / icon for frame-1 rendering
                  // with extra vertical headroom so large operator glyphs stay
                  // dead-center without UILabel line-height clipping.
                  Positioned(
                    left: 0,
                    top:
                        -innerDiameter * 0.15 -
                        (widget.showSubLabel ? innerDiameter * 0.05 : 0.0),
                    width: innerDiameter,
                    height: innerDiameter * 1.30,
                    child: Center(
                      child: _buildKeyContent(
                        t,
                        innerDiameter,
                        isEquals,
                        isOp,
                        isUtil,
                      ),
                    ),
                  ),

                  // 6. Optional micro-label under the icon (e.g. `auto` on `=`).
                  // Always mounted when configured and toggled via alpha so
                  // native UIKit never leaves a stale text subview behind.
                  if (widget.subLabel != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: innerDiameter * 0.11,
                      child: Text(
                        widget.subLabel!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'YanoneKaffeesatz-Bold',
                          fontSize: (innerDiameter * 0.18).clamp(12.0, 15.0),
                          letterSpacing: 0.6,
                          color: widget.showSubLabel
                              ? (isEquals ? t.equalsTextColor : t.opTextColor)
                              : const Color(0x00000000),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient _buildBorderGradient(
    CalculatorTheme t,
    bool isEquals,
    bool isOp,
  ) {
    if (isEquals) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [t.equalsBorderTop, t.equalsBorderMid, t.equalsBorderBottom],
        stops: const [0.0, 0.38, 1.0],
      );
    }
    if (isOp) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [t.opBorderTop, t.opBorderMid, t.opBorderBottom],
        stops: const [0.0, 0.35, 1.0],
      );
    }
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [t.keyBorderTop, t.keyBorderMid, t.keyBorderBottom],
      stops: const [0.0, 0.32, 1.0],
    );
  }

  LinearGradient _buildFillGradient(
    CalculatorTheme t,
    bool isEquals,
    bool isOp,
  ) {
    if (isEquals) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [t.equalsFillTop, t.equalsFillMid, t.equalsFillBottom],
        stops: const [0.0, 0.42, 1.0],
      );
    }
    if (isOp) {
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [t.opFillTop, t.opFillBottom],
      );
    }
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [t.keyFillTop, t.keyFillBottom],
    );
  }

  Widget _buildKeyContent(
    CalculatorTheme t,
    double diameter,
    bool isEquals,
    bool isOp,
    bool isUtil,
  ) {
    if (widget.icon != null) {
      final double iconSize = isEquals
          ? diameter * 0.54
          : (isOp ? diameter * 0.56 : diameter * 0.44);
      return Icon(
        widget.icon!,
        size: iconSize,
        color: isEquals
            ? t.equalsTextColor
            : (isOp
                  ? t.opTextColor
                  : (isUtil ? t.utilityTextColor : t.digitTextColor)),
      );
    }

    final text = widget.label ?? '';
    final isBrackets = text == '( )';
    final isWideLabel = text.length >= 2;
    final double fontSize = isEquals
        ? diameter * 0.90
        : (isOp
              ? diameter * 0.94
              : (isUtil
                    ? (isWideLabel ? diameter * 0.50 : diameter * 0.58)
                    : diameter * 0.49));

    final String fontFamily = isEquals
        ? 'YanoneKaffeesatz-Bold'
        : (isUtil ? 'YanoneKaffeesatz-SemiBold' : 'YanoneKaffeesatz-Bold');

    final Color color = isEquals
        ? t.equalsTextColor
        : (isOp
              ? t.opTextColor
              : (isUtil ? t.utilityTextColor : t.digitTextColor));

    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        color: color,
        letterSpacing: isBrackets ? 1.0 : (isWideLabel ? -0.4 : 0.0),
      ),
    );
  }
}
