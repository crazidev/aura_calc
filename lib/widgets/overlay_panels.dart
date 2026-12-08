import 'package:dartnative/dartnative.dart';

import '../engine/calculator_engine.dart';
import '../engine/unit_converter.dart';
import '../theme/calculator_theme.dart';
import 'liquid_glass_toolbar.dart';

/// Contextual Liquid Glass floating tray displayed beneath the top toolbar
/// when the user activates Theme Switcher (`•••`), Unit Converter (`⇆`),
/// or History (`✎`).
class CalculatorOverlayPanel extends StatelessWidget {
  final CalculatorTheme theme;
  final ActiveToolbarPanel activePanel;
  final List<CalcHistoryItem> history;
  final ValueChanged<CalculatorThemeId> onSelectTheme;
  final ValueChanged<UnitConversionPreset> onApplyConversion;
  final ValueChanged<CalcHistoryItem> onSelectHistory;
  final VoidCallback onClearHistory;

  const CalculatorOverlayPanel({
    super.key,
    required this.theme,
    required this.activePanel,
    required this.history,
    required this.onSelectTheme,
    required this.onApplyConversion,
    required this.onSelectHistory,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    if (activePanel == ActiveToolbarPanel.none ||
        activePanel == ActiveToolbarPanel.scientific ||
        activePanel == ActiveToolbarPanel.themes) {
      return const SizedBox.shrink();
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final trayWidth = (screenWidth - 36.0).clamp(240.0, 480.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 2),
      child: Container(
        width: trayWidth,
        padding: const EdgeInsets.all(1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.headerTrackBorderTop, theme.headerTrackBorderBottom],
          ),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [theme.headerTrackFillTop, theme.headerTrackFillBottom],
            ),
          ),
          child: _buildPanelBody(),
        ),
      ),
    );
  }

  Widget _buildPanelBody() {
    switch (activePanel) {
      case ActiveToolbarPanel.themes:
        return _buildThemePicker();
      case ActiveToolbarPanel.converter:
        return _buildConverterStrip();
      case ActiveToolbarPanel.history:
        return _buildHistoryStrip();
      case ActiveToolbarPanel.none:
      case ActiveToolbarPanel.scientific:
        return const SizedBox.shrink();
    }
  }

  Widget _buildThemePicker() {
    return Row(
      children: [
        for (var i = 0; i < CalculatorTheme.all.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _buildThemeOption(CalculatorTheme.all[i])),
        ],
      ],
    );
  }

  Widget _buildThemeOption(CalculatorTheme option) {
    final selected = option.id == theme.id;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onSelectTheme(option.id);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected ? theme.toolbarActiveFill : const Color(0x12FFFFFF),
          border: Border.all(
            color: selected ? const Color(0x70FFFFFF) : const Color(0x22FFFFFF),
            width: selected ? 1.1 : 0.8,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: option.swatchColor,
                border: Border.all(color: const Color(0xAAFFFFFF), width: 1.2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              option.name,
              style: TextStyle(
                fontFamily: selected
                    ? 'YanoneKaffeesatz-Bold'
                    : 'YanoneKaffeesatz-Medium',
                fontSize: 12.5,
                color: theme.toolbarIconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConverterStrip() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < UnitConverter.presets.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.lightImpact();
                onApplyConversion(UnitConverter.presets[i]);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: const Color(0x1EFFFFFF),
                ),
                child: Text(
                  UnitConverter.presets[i].label,
                  style: TextStyle(
                    fontFamily: 'YanoneKaffeesatz-SemiBold',
                    fontSize: 12.5,
                    color: theme.toolbarIconColor,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryStrip() {
    if (history.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          'No history yet — solve an expression to save it.',
          style: TextStyle(
            fontFamily: 'YanoneKaffeesatz-Medium',
            fontSize: 12,
            color: theme.toolbarIconColor.withOpacity(0.85),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < history.length && i < 6; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelectHistory(history[i]);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(13),
                        color: const Color(0x1EFFFFFF),
                      ),
                      child: Text(
                        '${history[i].expression} ${history[i].result}',
                        style: TextStyle(
                          fontFamily: 'YanoneKaffeesatz-SemiBold',
                          fontSize: 12,
                          color: theme.toolbarIconColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.lightImpact();
            onClearHistory();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0x24000000),
            ),
            child: Text(
              'Clear',
              style: TextStyle(
                fontFamily: 'YanoneKaffeesatz-SemiBold',
                fontSize: 11.5,
                color: theme.toolbarIconColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
