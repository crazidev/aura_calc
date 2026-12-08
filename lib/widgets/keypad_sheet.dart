import 'package:dartnative/dartnative.dart';

import '../theme/calculator_theme.dart';
import '../theme/lucide_icons.dart';
import 'tactile_key.dart';

/// Dark matte rounded-top keypad deck containing the drag handle and the
/// 5×4 responsive tactile button grid matching the reference mockups.
class KeypadSheet extends StatelessWidget {
  final CalculatorTheme theme;
  final bool showScientificStrip;
  final bool autoEvaluate;
  final VoidCallback onToggleAutoEvaluate;
  final VoidCallback onToggleScientificStrip;
  final VoidCallback onClearAll;
  final VoidCallback onPercent;
  final VoidCallback onParentheses;
  final ValueChanged<String> onOperator;
  final ValueChanged<String> onDigit;
  final VoidCallback onDecimal;
  final VoidCallback onBackspace;
  final VoidCallback onEquals;
  final ValueChanged<String> onScientific;

  const KeypadSheet({
    super.key,
    required this.theme,
    required this.showScientificStrip,
    required this.autoEvaluate,
    required this.onToggleAutoEvaluate,
    required this.onToggleScientificStrip,
    required this.onClearAll,
    required this.onPercent,
    required this.onParentheses,
    required this.onOperator,
    required this.onDigit,
    required this.onDecimal,
    required this.onBackspace,
    required this.onEquals,
    required this.onScientific,
  });

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final size = MediaQuery.sizeOf(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final bottomPad = bottomInset > 12 ? bottomInset : 18.0;

    // Deterministic synchronous circular key diameter from viewport width —
    // avoids deferred LayoutBuilder/AspectRatio passes so all button labels
    // render on the very first frame.
    const horizontalPad = 16.0;
    const colGap = 12.0;
    const rowGap = 12.0;
    final rawDiameter = (size.width - (horizontalPad * 2) - (colGap * 3)) / 4.0;
    final maxByHeight = (size.height * 0.56 - (rowGap * 4) - 56.0) / 5.0;
    final diameter = (rawDiameter < maxByHeight ? rawDiameter : maxByHeight)
        .clamp(56.0, 92.0)
        .floorToDouble();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [t.deckTopColor, t.deckBottomColor],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPad,
          10,
          horizontalPad,
          bottomPad,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Centered top drag-handle pill (tap to expand/collapse scientific keys).
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onToggleScientificStrip();
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 14),
                child: Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: t.handleColor,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: const Color(0x14FFFFFF),
                        width: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Optional compact scientific strip toggled by the handle or `√x`.
            if (showScientificStrip) ...[
              _buildScientificRow(t),
              const SizedBox(height: 12),
            ],

            // 5×4 primary tactile calculator key grid.
            _buildKeyRow([
              TactileKey(
                label: 'AC',
                diameter: diameter,
                kind: TactileKeyKind.utility,
                theme: t,
                onTap: onClearAll,
              ),
              TactileKey(
                icon: LucideIcons.percent,
                diameter: diameter,
                kind: TactileKeyKind.utility,
                theme: t,
                onTap: onPercent,
              ),
              TactileKey(
                label: '( )',
                diameter: diameter,
                kind: TactileKeyKind.utility,
                theme: t,
                onTap: onParentheses,
              ),
              TactileKey(
                icon: LucideIcons.divide,
                diameter: diameter,
                kind: TactileKeyKind.operatorKey,
                theme: t,
                onTap: () => onOperator('÷'),
              ),
            ]),
            const SizedBox(height: rowGap),
            _buildKeyRow([
              TactileKey(
                label: '7',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('7'),
              ),
              TactileKey(
                label: '8',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('8'),
              ),
              TactileKey(
                label: '9',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('9'),
              ),
              TactileKey(
                icon: LucideIcons.x,
                diameter: diameter,
                kind: TactileKeyKind.operatorKey,
                theme: t,
                onTap: () => onOperator('×'),
              ),
            ]),
            const SizedBox(height: rowGap),
            _buildKeyRow([
              TactileKey(
                label: '4',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('4'),
              ),
              TactileKey(
                label: '5',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('5'),
              ),
              TactileKey(
                label: '6',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('6'),
              ),
              TactileKey(
                icon: LucideIcons.minus,
                diameter: diameter,
                kind: TactileKeyKind.operatorKey,
                theme: t,
                onTap: () => onOperator('−'),
              ),
            ]),
            const SizedBox(height: rowGap),
            _buildKeyRow([
              TactileKey(
                label: '1',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('1'),
              ),
              TactileKey(
                label: '2',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('2'),
              ),
              TactileKey(
                label: '3',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('3'),
              ),
              TactileKey(
                icon: LucideIcons.plus,
                diameter: diameter,
                kind: TactileKeyKind.operatorKey,
                theme: t,
                adjacentSpill: AdjacentGlowEdge.bottom,
                onTap: () => onOperator('+'),
              ),
            ]),
            const SizedBox(height: rowGap),
            _buildKeyRow([
              TactileKey(
                label: '0',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: () => onDigit('0'),
              ),
              TactileKey(
                label: '.',
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                onTap: onDecimal,
              ),
              TactileKey(
                icon: CupertinoIcons.delete_left,
                diameter: diameter,
                kind: TactileKeyKind.digit,
                theme: t,
                adjacentSpill: AdjacentGlowEdge.right,
                onTap: onBackspace,
                onLongPress: onClearAll,
              ),
              SizedBox(
                width: diameter,
                height: diameter,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    TactileKey(
                      icon: LucideIcons.equal,
                      diameter: diameter,
                      kind: TactileKeyKind.equals,
                      theme: t,
                      subLabel: 'auto',
                      showSubLabel: autoEvaluate,
                      onTap: onEquals,
                      onLongPress: onToggleAutoEvaluate,
                    ),
                    Positioned(
                      left: 0,
                      top: 4,
                      child: _AutoEqualsMiniSwitch(
                        theme: t,
                        enabled: autoEvaluate,
                        onToggle: onToggleAutoEvaluate,
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildKeyRow(List<Widget> keys) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: keys,
    );
  }

  Widget _buildScientificRow(CalculatorTheme t) {
    const items = ['x²', '1/x', 'π', '^', 'sin', 'cos'];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.mediumImpact();
                final fn = items[i];
                if (fn == '^') {
                  onOperator('^');
                } else {
                  onScientific(fn);
                }
              },
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [t.keyFillTop, t.keyFillBottom],
                  ),
                  border: Border.all(color: t.keyBorderTop, width: 0.9),
                ),
                child: Text(
                  items[i],
                  style: TextStyle(
                    fontFamily: 'YanoneKaffeesatz-SemiBold',
                    fontSize: 17,
                    color: t.utilityTextColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Compact, fancy theme-matched toggle switch sitting on the left shoulder of
/// the `=` key. Sized cleanly with [SizedBox] and toggled either by
/// long-pressing `=` or tapping the switch directly.
class _AutoEqualsMiniSwitch extends StatelessWidget {
  final CalculatorTheme theme;
  final bool enabled;
  final VoidCallback onToggle;

  const _AutoEqualsMiniSwitch({
    required this.theme,
    required this.enabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    const double width = 30.0;
    const double height = 17.0;
    const double borderWidth = 1.2;
    const double innerWidth = width - (borderWidth * 2);
    const double innerHeight = height - (borderWidth * 2);
    const double thumbInset = 1.5;
    const double thumbSize = innerHeight - (thumbInset * 2);
    final double thumbLeft = enabled
        ? innerWidth - thumbSize - thumbInset
        : thumbInset;
    final t = theme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onToggle();
      },
      child: SizedBox(
        width: width,
        height: height,
        child: Container(
          padding: const EdgeInsets.all(borderWidth),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(height / 2),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: enabled
                  ? [t.equalsBorderTop, t.equalsBorderMid, t.equalsBorderBottom]
                  : [
                      t.swatchBorderTop,
                      t.swatchBorderMid,
                      t.swatchBorderBottom,
                    ],
              stops: const [0.0, 0.4, 1.0],
            ),
          ),
          child: Container(
            width: innerWidth,
            height: innerHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(innerHeight / 2),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: enabled
                    ? [t.equalsFillTop, t.equalsFillMid, t.equalsFillBottom]
                    : [t.displayGradient[2], t.displayGradient[4]],
                stops: enabled ? const [0.0, 0.45, 1.0] : const [0.0, 1.0],
              ),
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  left: thumbLeft,
                  top: thumbInset,
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: enabled ? t.equalsTextColor : t.resultTextColor,
                      border: Border.all(
                        color: enabled
                            ? t.equalsBorderTop.withOpacity(0.45)
                            : t.swatchBorderTop.withOpacity(0.45),
                        width: 0.7,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
