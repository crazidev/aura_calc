import 'package:dartnative/dartnative.dart';

import '../engine/calculator_engine.dart';
import '../engine/unit_converter.dart';
import '../theme/calculator_theme.dart';
import '../widgets/keypad_sheet.dart';
import '../widgets/liquid_glass_display.dart';
import '../widgets/liquid_glass_toolbar.dart';
import '../widgets/overlay_panels.dart';

/// Main calculator screen pairing the vibrant vertical gradient canvas,
/// separate floating Liquid Glass toolbar pills, Liquid Glass input container,
/// and sculpted 3D tactile keypad sheet.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final CalculatorEngine _engine = CalculatorEngine();
  CalculatorThemeId _themeId = CalculatorThemeId.sunset;
  ActiveToolbarPanel _activePanel = ActiveToolbarPanel.none;
  bool _showScientificStrip = false;
  bool _signPulse = false;

  CalculatorTheme get _theme => CalculatorTheme.byId(_themeId);

  void _togglePanel(ActiveToolbarPanel panel) {
    setState(() {
      if (_activePanel == panel) {
        _activePanel = ActiveToolbarPanel.none;
      } else {
        _activePanel = panel;
      }
      if (panel == ActiveToolbarPanel.scientific) {
        _showScientificStrip = _activePanel == ActiveToolbarPanel.scientific;
      }
    });
  }

  void _handleSignToggle() {
    setState(() {
      _engine.toggleSign();
      _activePanel = ActiveToolbarPanel.none;
      _showScientificStrip = false;
      _signPulse = true;
    });
  }

  void _handleSquareRoot() {
    setState(() {
      _engine.applySquareRoot();
    });
  }

  void _handleApplyConversion(UnitConversionPreset preset) {
    final current = _engine.numericValue;
    if (current == null) return;
    final converted = preset.convert(current);
    setState(() {
      _engine.setResultValue(
        converted,
        '${CalculatorEngine.formatNumber(current)}${preset.fromUnit}→${preset.toUnit}=',
      );
      _activePanel = ActiveToolbarPanel.none;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = _theme;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      brightness: t.statusBrightness,
      backgroundColor: t.deckBottomColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Clean full-screen theme gradient behind the toolbar & display —
          // updates synchronously on the same frame as keypad & text.
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: t.displayGradient,
                stops: t.displayStops,
              ),
            ),
          ),

          // Main vertical layout: Toolbar + Overlay + Liquid Glass Input + Keypad.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: topInset + 10),

              // Separate left & right Liquid Glass pills with inline theme picker.
              LiquidGlassToolbar(
                theme: t,
                activePanel: _activePanel,
                signHighlighted: _signPulse,
                onToggleSign: _handleSignToggle,
                onSquareRoot: _handleSquareRoot,
                onToggleScientific: () =>
                    _togglePanel(ActiveToolbarPanel.scientific),
                onToggleConverter: () =>
                    _togglePanel(ActiveToolbarPanel.converter),
                onToggleHistory: () => _togglePanel(ActiveToolbarPanel.history),
                onToggleThemes: () => _togglePanel(ActiveToolbarPanel.themes),
                onCloseThemes: () {
                  setState(() {
                    _activePanel = ActiveToolbarPanel.none;
                  });
                },
                onSelectTheme: (id) {
                  setState(() {
                    _themeId = id;
                  });
                },
              ),

              // Contextual Liquid Glass tray (Converter / History).
              CalculatorOverlayPanel(
                theme: t,
                activePanel: _activePanel,
                history: _engine.history,
                onSelectTheme: (id) {
                  setState(() {
                    _themeId = id;
                    _activePanel = ActiveToolbarPanel.none;
                  });
                },
                onApplyConversion: _handleApplyConversion,
                onSelectHistory: (item) {
                  setState(() {
                    _engine.recallHistory(item);
                    _activePanel = ActiveToolbarPanel.none;
                  });
                },
                onClearHistory: () {
                  setState(() {
                    _engine.clearHistory();
                  });
                },
              ),

              // Flexible spacer pushing the Liquid Glass input container cleanly
              // right above the keypad sheet.
              const Expanded(child: SizedBox()),

              // Liquid Glass calculator input & result container.
              LiquidGlassDisplay(
                theme: t,
                expression: _engine.expression,
                displayValue: _engine.displayValue,
                justEvaluated: _engine.justEvaluated,
                onSwipeDelete: () {
                  setState(() => _engine.backspace());
                },
              ),

              // Matte sculpted 3D tactile keypad sheet.
              KeypadSheet(
                theme: t,
                showScientificStrip: _showScientificStrip,
                autoEvaluate: _engine.autoEvaluate,
                onToggleAutoEvaluate: () {
                  setState(() {
                    _engine.setAutoEvaluate(!_engine.autoEvaluate);
                  });
                },
                onToggleScientificStrip: () {
                  setState(() {
                    _showScientificStrip = !_showScientificStrip;
                    _activePanel = _showScientificStrip
                        ? ActiveToolbarPanel.scientific
                        : ActiveToolbarPanel.none;
                  });
                },
                onClearAll: () => setState(() {
                  _engine.clearAll();
                  _signPulse = false;
                }),
                onPercent: () => setState(() => _engine.inputPercent()),
                onParentheses: () => setState(() => _engine.inputParentheses()),
                onOperator: (op) => setState(() => _engine.inputOperator(op)),
                onDigit: (d) => setState(() => _engine.inputDigit(d)),
                onDecimal: () => setState(() => _engine.inputDecimal()),
                onBackspace: () => setState(() => _engine.backspace()),
                onEquals: () => setState(() => _engine.evaluate()),
                onScientific: (fn) =>
                    setState(() => _engine.applyScientific(fn)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
