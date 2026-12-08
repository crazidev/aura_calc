import 'package:dartnative/dartnative.dart';

import '../theme/calculator_theme.dart';

/// Clean, borderless calculator output display sitting directly on the
/// vibrant theme gradient — no Liquid Glass box around it, matching IMG_2007.
class LiquidGlassDisplay extends StatelessWidget {
  final CalculatorTheme theme;
  final String expression;
  final String displayValue;
  final bool justEvaluated;
  final VoidCallback onSwipeDelete;

  const LiquidGlassDisplay({
    super.key,
    required this.theme,
    required this.expression,
    required this.displayValue,
    required this.justEvaluated,
    required this.onSwipeDelete,
  });

  /// Computes the largest font size that lets [value] fill up to ~94% of
  /// [maxWidth] using Yanone Kaffeesatz Bold's condensed glyph metrics.
  double _computeFittedFontSize(
    String value,
    double maxWidth, {
    required double maxSize,
    required double minSize,
  }) {
    if (value.isEmpty) return maxSize;
    double units = 0.0;
    for (var i = 0; i < value.length; i++) {
      final ch = value[i];
      if (ch == ',' || ch == '.') {
        units += 0.20;
      } else if (ch == '(' || ch == ')') {
        units += 0.28;
      } else if (ch == '+' ||
          ch == '−' ||
          ch == '×' ||
          ch == '÷' ||
          ch == '%' ||
          ch == '=') {
        units += 0.46;
      } else {
        units += 0.40;
      }
    }
    if (units <= 0) return maxSize;
    final fitted = (maxWidth * 0.94) / units;
    return fitted.clamp(minSize, maxSize);
  }

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final contentWidth = (screenWidth - 40.0).clamp(240.0, 480.0);
    final resultFontSize = _computeFittedFontSize(
      displayValue,
      contentWidth,
      maxSize: 96.0,
      minSize: 34.0,
    );
    final exprFontSize = _computeFittedFontSize(
      expression,
      contentWidth,
      maxSize: 32.0,
      minSize: 20.0,
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0).abs() > 180) {
          HapticFeedback.lightImpact();
          onSwipeDelete();
        }
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
        child: SizedBox(
          width: contentWidth,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: contentWidth,
                child: Text(
                  expression.isEmpty ? ' ' : expression,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'YanoneKaffeesatz-Bold',
                    fontSize: exprFontSize,
                    color: t.resultTextColor,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              SizedBox(
                width: contentWidth,
                child: Text(
                  displayValue.isEmpty ? ' ' : displayValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'YanoneKaffeesatz-Bold',
                    fontSize: resultFontSize,
                    color: t.resultTextColor,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
