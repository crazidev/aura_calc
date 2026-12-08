import 'package:dartnative/dartnative.dart';

import '../theme/calculator_theme.dart';

enum ActiveToolbarPanel { none, scientific, converter, history, themes }

/// Native DartNative Liquid Glass toolbar with symmetrical inline theme picker:
///
/// - **Default**: Left `GlassEffectContainer` (`180×46`) holds the 4 calculator
///   tools (`±`, `√x`, `⇆`, `✎`); Right `GlassEffectContainer` (`46×46`) shows
///   the plain `CupertinoIcons.paintbrush_fill` theme icon (no background fill).
/// - **Theme picker open**: Left smoothly collapses to 1 icon (`46×46`), while
///   Right smoothly expands as ONE combined `GlassEffectContainer` (`189×46`)
///   holding the 3 theme swatches (tick ONLY on the selected theme), a divider,
///   and the staying theme icon on the right.
class LiquidGlassToolbar extends StatelessWidget {
  final CalculatorTheme theme;
  final ActiveToolbarPanel activePanel;
  final bool signHighlighted;
  final VoidCallback onToggleSign;
  final VoidCallback onSquareRoot;
  final VoidCallback onToggleScientific;
  final VoidCallback onToggleConverter;
  final VoidCallback onToggleHistory;
  final VoidCallback onToggleThemes;
  final VoidCallback onCloseThemes;
  final ValueChanged<CalculatorThemeId> onSelectTheme;

  const LiquidGlassToolbar({
    super.key,
    required this.theme,
    required this.activePanel,
    required this.signHighlighted,
    required this.onToggleSign,
    required this.onSquareRoot,
    required this.onToggleScientific,
    required this.onToggleConverter,
    required this.onToggleHistory,
    required this.onToggleThemes,
    required this.onCloseThemes,
    required this.onSelectTheme,
  });

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final barWidth = (screenWidth - 40.0).clamp(260.0, 480.0);
    const double barHeight = 46.0;
    const double slotWidth = 43.0;
    const double pillWidth = 180.0;
    const Duration morphDuration = Duration(milliseconds: 280);

    final bool isThemeOpen = activePanel == ActiveToolbarPanel.themes;
    final Color iconColor = t.digitTextColor;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: barWidth,
        height: barHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left Liquid Glass toolbar: 4 tools (180pt) <-> 1 icon (46pt).
            GlassEffectContainer(
              borderRadius: BorderRadius.circular(barHeight / 2),
              interactive: true,
              style: GlassStyle.clear,
              brightness: t.glassBrightness,
              child: AnimatedContainer(
                duration: morphDuration,
                curve: Curves.easeInOut,
                width: isThemeOpen ? barHeight : pillWidth,
                height: barHeight,
                child: isThemeOpen
                    ? _GlassToolbarSlot(
                        width: barHeight,
                        height: barHeight,
                        onTap: onCloseThemes,
                        child: Icon(
                          CupertinoIcons.square_grid_2x2,
                          size: 21,
                          color: iconColor,
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _GlassToolbarSlot(
                              width: slotWidth,
                              height: barHeight,
                              onTap: onToggleSign,
                              child: Icon(
                                CupertinoIcons.plus_slash_minus,
                                size: 22,
                                color: iconColor,
                              ),
                            ),
                            _GlassToolbarSlot(
                              width: slotWidth,
                              height: barHeight,
                              onTap: () {
                                onSquareRoot();
                                onToggleScientific();
                              },
                              child: Text(
                                '√x',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'YanoneKaffeesatz-Bold',
                                  fontSize: 21,
                                  color: iconColor,
                                  letterSpacing: -0.4,
                                ),
                              ),
                            ),
                            _GlassToolbarSlot(
                              width: slotWidth,
                              height: barHeight,
                              onTap: onToggleConverter,
                              child: Icon(
                                CupertinoIcons.arrow_right_arrow_left,
                                size: 23,
                                color: iconColor,
                              ),
                            ),
                            _GlassToolbarSlot(
                              width: slotWidth,
                              height: barHeight,
                              onTap: onToggleHistory,
                              child: Icon(
                                CupertinoIcons.scribble,
                                size: 24,
                                color: iconColor,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),

            // Right ONE combined Liquid Glass container:
            // - Closed (46pt): clean paintbrush theme icon (no colored bg)
            // - Open (189pt): 3 theme swatch buttons | vertical divider | staying theme icon
            GlassEffectContainer(
              borderRadius: BorderRadius.circular(barHeight / 2),
              interactive: true,
              style: GlassStyle.clear,
              brightness: t.glassBrightness,
              child: AnimatedContainer(
                duration: morphDuration,
                curve: Curves.easeInOut,
                width: isThemeOpen ? pillWidth + 9.0 : barHeight,
                height: barHeight,
                child: isThemeOpen
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            for (final option in CalculatorTheme.all)
                              _ThemeSwatchSlot(
                                width: slotWidth,
                                height: barHeight,
                                option: option,
                                selected: option.id == t.id,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  onSelectTheme(option.id);
                                },
                              ),
                            Container(
                              width: 1.0,
                              height: 22.0,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x47FFFFFF),
                                borderRadius: BorderRadius.circular(0.5),
                              ),
                            ),
                            _GlassToolbarSlot(
                              width: slotWidth,
                              height: barHeight,
                              onTap: onCloseThemes,
                              child: Icon(
                                Icons.color_lens_rounded,
                                size: 23,
                                color: iconColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _GlassToolbarSlot(
                        width: barHeight,
                        height: barHeight,
                        onTap: onToggleThemes,
                        child: Icon(
                          Icons.color_lens_rounded,
                          size: 23,
                          color: iconColor,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeSwatchSlot extends StatelessWidget {
  final double width;
  final double height;
  final CalculatorTheme option;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeSwatchSlot({
    required this.width,
    required this.height,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const double outerSize = 28.0;
    const double borderWidth = 1.35;
    const double outerRadius = 5.0;
    const double innerRadius = outerRadius - borderWidth;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: width,
        height: height,
        child: Center(
          // Same nested gradient-rim button construction as TactileKey, with
          // 5px rounded corners and a border reflecting this theme's own color.
          child: Container(
            width: outerSize,
            height: outerSize,
            padding: const EdgeInsets.all(borderWidth),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(outerRadius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  option.swatchBorderTop,
                  option.swatchBorderMid,
                  option.swatchBorderBottom,
                ],
                stops: const [0.0, 0.38, 1.0],
              ),
            ),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(innerRadius),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [option.swatchFillTop, option.swatchFillBottom],
                ),
              ),
              // Always mount Icon and toggle alpha so switching themes never
              // leaves a stale checkmark subview behind.
              child: Icon(
                CupertinoIcons.checkmark,
                size: 15,
                color: selected
                    ? const Color(0xFFFFFFFF)
                    : const Color(0x00000000),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassToolbarSlot extends StatelessWidget {
  final double width;
  final double height;
  final VoidCallback onTap;
  final Widget child;

  const _GlassToolbarSlot({
    required this.width,
    required this.height,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: SizedBox(
        width: width,
        height: height,
        child: Center(child: child),
      ),
    );
  }
}
