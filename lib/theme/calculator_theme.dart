import 'package:dartnative/dartnative.dart';

enum CalculatorThemeId { sunset, cobalt, sage }

/// Exact visual token palette sampled directly from the three reference mockups:
/// - Sunset Amber (IMG_2007)
/// - Cobalt Cyan  (IMG_2008)
/// - Sage Charcoal (IMG_2009)
class CalculatorTheme {
  final CalculatorThemeId id;
  final String name;
  final Color swatchColor;
  final Color swatchBorderTop;
  final Color swatchBorderMid;
  final Color swatchBorderBottom;
  final Color swatchFillTop;
  final Color swatchFillBottom;

  // Full-bleed display canvas gradient (top -> bottom).
  final List<Color> displayGradient;
  final List<double> displayStops;

  // Top header toolbar tokens.
  final Brightness statusBrightness;
  final Brightness glassBrightness;
  final Color toolbarActiveFill;
  final Color toolbarIconColor;
  final Color headerTrackBorderTop;
  final Color headerTrackBorderBottom;
  final Color headerTrackFillTop;
  final Color headerTrackFillBottom;
  final Color headerThumbBorderTop;
  final Color headerThumbBorderMid;
  final Color headerThumbBorderBottom;
  final Color headerThumbFillTop;
  final Color headerThumbFillMid;
  final Color headerThumbFillBottom;

  // Display typography colors.
  final Color expressionTextColor;
  final Color resultTextColor;

  // Keypad sheet deck tokens.
  final Color deckTopColor;
  final Color deckBottomColor;
  final Color handleColor;

  // Standard / Digit key exact background & gradient border tokens.
  final Color keyBorderTop;
  final Color keyBorderMid;
  final Color keyBorderBottom;
  final Color keyFillTop;
  final Color keyFillBottom;
  final Color digitTextColor;
  final Color utilityTextColor;

  // Operator key exact background, subtle warm center tint & gradient border tokens.
  final Color opBorderTop;
  final Color opBorderMid;
  final Color opBorderBottom;
  final Color opFillTop;
  final Color opFillBottom;
  final Color opCenterGlow;
  final Color opTextColor;

  // Equals button exact gradient & border tokens.
  final Color equalsBorderTop;
  final Color equalsBorderMid;
  final Color equalsBorderBottom;
  final Color equalsFillTop;
  final Color equalsFillMid;
  final Color equalsFillBottom;
  final Color equalsTextColor;

  // Subtle ambient warm tint cast onto the edge of `⌫` and `+` next to `=`.
  final Color equalsSpillColor;

  const CalculatorTheme({
    required this.id,
    required this.name,
    required this.swatchColor,
    required this.swatchBorderTop,
    required this.swatchBorderMid,
    required this.swatchBorderBottom,
    required this.swatchFillTop,
    required this.swatchFillBottom,
    required this.displayGradient,
    required this.displayStops,
    required this.statusBrightness,
    required this.glassBrightness,
    required this.toolbarActiveFill,
    required this.toolbarIconColor,
    required this.headerTrackBorderTop,
    required this.headerTrackBorderBottom,
    required this.headerTrackFillTop,
    required this.headerTrackFillBottom,
    required this.headerThumbBorderTop,
    required this.headerThumbBorderMid,
    required this.headerThumbBorderBottom,
    required this.headerThumbFillTop,
    required this.headerThumbFillMid,
    required this.headerThumbFillBottom,
    required this.expressionTextColor,
    required this.resultTextColor,
    required this.deckTopColor,
    required this.deckBottomColor,
    required this.handleColor,
    required this.keyBorderTop,
    required this.keyBorderMid,
    required this.keyBorderBottom,
    required this.keyFillTop,
    required this.keyFillBottom,
    required this.digitTextColor,
    required this.utilityTextColor,
    required this.opBorderTop,
    required this.opBorderMid,
    required this.opBorderBottom,
    required this.opFillTop,
    required this.opFillBottom,
    required this.opCenterGlow,
    required this.opTextColor,
    required this.equalsBorderTop,
    required this.equalsBorderMid,
    required this.equalsBorderBottom,
    required this.equalsFillTop,
    required this.equalsFillMid,
    required this.equalsFillBottom,
    required this.equalsTextColor,
    required this.equalsSpillColor,
  });

  static const CalculatorTheme sunset = CalculatorTheme(
    id: CalculatorThemeId.sunset,
    name: 'Sunset',
    swatchColor: Color(0xFFF2792A),
    swatchBorderTop: Color(0xFFFFE5B4),
    swatchBorderMid: Color(0xFFE56F20),
    swatchBorderBottom: Color(0xFF7D2A05),
    swatchFillTop: Color(0xFFFF9B4D),
    swatchFillBottom: Color(0xFFCC5310),
    displayGradient: [
      Color(0xFF6B1C03),
      Color(0xFF9E3306),
      Color(0xFFCE5410),
      Color(0xFFED7022),
      Color(0xFFF47C2C),
    ],
    displayStops: [0.0, 0.14, 0.30, 0.56, 1.0],
    statusBrightness: Brightness.dark,
    glassBrightness: Brightness.dark,
    toolbarActiveFill: Color(0x24FFFFFF),
    toolbarIconColor: Color(0xFFFFD8B5),
    headerTrackBorderTop: Color(0x1F591400),
    headerTrackBorderBottom: Color(0x2EFFB478),
    headerTrackFillTop: Color(0x664A1200),
    headerTrackFillBottom: Color(0x307A2204),
    headerThumbBorderTop: Color(0x59FFBA84),
    headerThumbBorderMid: Color(0x22A83A08),
    headerThumbBorderBottom: Color(0x3D631902),
    headerThumbFillTop: Color(0x26FFB378),
    headerThumbFillMid: Color(0x04000000),
    headerThumbFillBottom: Color(0x17FF8F45),
    expressionTextColor: Color(0xFF5A1205),
    resultTextColor: Color(0xFF4F0C02),
    deckTopColor: Color(0xFF3B2A20),
    deckBottomColor: Color(0xFF31221B),
    handleColor: Color(0xFF140C07),
    keyBorderTop: Color(0xFF6A584D),
    keyBorderMid: Color(0xFF3A2A20),
    keyBorderBottom: Color(0xFF231710),
    keyFillTop: Color(0xFF3A2A20),
    keyFillBottom: Color(0xFF34241C),
    digitTextColor: Color(0xFFF5EFEA),
    utilityTextColor: Color(0xFFD4C8BF),
    opBorderTop: Color(0xFF7A5D4B),
    opBorderMid: Color(0xFF4A3122),
    opBorderBottom: Color(0xFF2A1A11),
    opFillTop: Color(0xFF493020),
    opFillBottom: Color(0xFF593621),
    opCenterGlow: Color(0x888F491C),
    opTextColor: Color(0xFFEF7E38),
    equalsBorderTop: Color(0xFFFFE5B4),
    equalsBorderMid: Color(0xFFE56F20),
    equalsBorderBottom: Color(0xFF7D2A05),
    equalsFillTop: Color(0xFFFFB460),
    equalsFillMid: Color(0xFFFD8435),
    equalsFillBottom: Color(0xFFFCB96B),
    equalsTextColor: Color(0xFF5E1606),
    equalsSpillColor: Color(0x47FF852B),
  );

  static const CalculatorTheme cobalt = CalculatorTheme(
    id: CalculatorThemeId.cobalt,
    name: 'Cobalt',
    swatchColor: Color(0xFF2162FF),
    swatchBorderTop: Color(0xFFC2DCFF),
    swatchBorderMid: Color(0xFF2463FF),
    swatchBorderBottom: Color(0xFF071A7A),
    swatchFillTop: Color(0xFF4B89FF),
    swatchFillBottom: Color(0xFF1242DC),
    displayGradient: [
      Color(0xFF04106B),
      Color(0xFF0B25AA),
      Color(0xFF1547EA),
      Color(0xFF2463FF),
      Color(0xFF3677FF),
    ],
    displayStops: [0.0, 0.14, 0.32, 0.58, 1.0],
    statusBrightness: Brightness.dark,
    glassBrightness: Brightness.dark,
    toolbarActiveFill: Color(0x24FFFFFF),
    toolbarIconColor: Color(0xFFD6E8FF),
    headerTrackBorderTop: Color(0x22001070),
    headerTrackBorderBottom: Color(0x3082B2FF),
    headerTrackFillTop: Color(0x66020D5C),
    headerTrackFillBottom: Color(0x30082099),
    headerThumbBorderTop: Color(0x597EAEFF),
    headerThumbBorderMid: Color(0x220E36BD),
    headerThumbBorderBottom: Color(0x3D031578),
    headerThumbFillTop: Color(0x247AA8FF),
    headerThumbFillMid: Color(0x04000000),
    headerThumbFillBottom: Color(0x164579FF),
    expressionTextColor: Color(0xFF071563),
    resultTextColor: Color(0xFF051054),
    deckTopColor: Color(0xFF212844),
    deckBottomColor: Color(0xFF1D203F),
    handleColor: Color(0xFF0B0F1A),
    keyBorderTop: Color(0xFF515A74),
    keyBorderMid: Color(0xFF252D49),
    keyBorderBottom: Color(0xFF13182B),
    keyFillTop: Color(0xFF222943),
    keyFillBottom: Color(0xFF1E253D),
    digitTextColor: Color(0xFFF3F6FC),
    utilityTextColor: Color(0xFFC7D0E4),
    opBorderTop: Color(0xFF546A7C),
    opBorderMid: Color(0xFF26404D),
    opBorderBottom: Color(0xFF152430),
    opFillTop: Color(0xFF233C49),
    opFillBottom: Color(0xFF274E55),
    opCenterGlow: Color(0x882A7573),
    opTextColor: Color(0xFF55D7BB),
    equalsBorderTop: Color(0xFFC8FFFF),
    equalsBorderMid: Color(0xFF33CCA5),
    equalsBorderBottom: Color(0xFF0E5E4F),
    equalsFillTop: Color(0xFF82FFF1),
    equalsFillMid: Color(0xFF4CE4BE),
    equalsFillBottom: Color(0xFF86FEF5),
    equalsTextColor: Color(0xFF0B2B39),
    equalsSpillColor: Color(0x474CE4BE),
  );

  static const CalculatorTheme sage = CalculatorTheme(
    id: CalculatorThemeId.sage,
    name: 'Sage',
    swatchColor: Color(0xFF97B198),
    swatchBorderTop: Color(0xFFE3F4E4),
    swatchBorderMid: Color(0xFF8FA990),
    swatchBorderBottom: Color(0xFF384A3A),
    swatchFillTop: Color(0xFFB3C9B4),
    swatchFillBottom: Color(0xFF6B836D),
    displayGradient: [
      Color(0xFF2D3A2F),
      Color(0xFF4A5C4C),
      Color(0xFF768D78),
      Color(0xFFA3BAA4),
      Color(0xFFBDD1BD),
    ],
    displayStops: [0.0, 0.15, 0.34, 0.62, 1.0],
    statusBrightness: Brightness.dark,
    glassBrightness: Brightness.light,
    toolbarActiveFill: Color(0x28FFFFFF),
    toolbarIconColor: Color(0xFFE8F5EA),
    headerTrackBorderTop: Color(0x1F344636),
    headerTrackBorderBottom: Color(0x30C8DFCA),
    headerTrackFillTop: Color(0x661C271E),
    headerTrackFillBottom: Color(0x30364738),
    headerThumbBorderTop: Color(0x59C2D8C4),
    headerThumbBorderMid: Color(0x22738A75),
    headerThumbBorderBottom: Color(0x38405342),
    headerThumbFillTop: Color(0x24C0D6C2),
    headerThumbFillMid: Color(0x04000000),
    headerThumbFillBottom: Color(0x1494AC96),
    expressionTextColor: Color(0xFF233524),
    resultTextColor: Color(0xFF1B2B1C),
    deckTopColor: Color(0xFF2F3430),
    deckBottomColor: Color(0xFF282D27),
    handleColor: Color(0xFF111311),
    keyBorderTop: Color(0xFF5A605B),
    keyBorderMid: Color(0xFF2F3430),
    keyBorderBottom: Color(0xFF1B1F1C),
    keyFillTop: Color(0xFF2D322E),
    keyFillBottom: Color(0xFF292E2A),
    digitTextColor: Color(0xFFF4F6F4),
    utilityTextColor: Color(0xFFCDD1CD),
    opBorderTop: Color(0xFF6D6256),
    opBorderMid: Color(0xFF44362B),
    opBorderBottom: Color(0xFF241D18),
    opFillTop: Color(0xFF44362B),
    opFillBottom: Color(0xFF583F2C),
    opCenterGlow: Color(0x88844A1D),
    opTextColor: Color(0xFFEB7D32),
    equalsBorderTop: Color(0xFFFFE5B4),
    equalsBorderMid: Color(0xFFE56F20),
    equalsBorderBottom: Color(0xFF7D2A05),
    equalsFillTop: Color(0xFFFFB460),
    equalsFillMid: Color(0xFFFD8435),
    equalsFillBottom: Color(0xFFF8B96C),
    equalsTextColor: Color(0xFF5E1606),
    equalsSpillColor: Color(0x47FF852B),
  );

  static const List<CalculatorTheme> all = <CalculatorTheme>[
    sunset,
    cobalt,
    sage,
  ];

  static CalculatorTheme byId(CalculatorThemeId id) {
    switch (id) {
      case CalculatorThemeId.sunset:
        return sunset;
      case CalculatorThemeId.cobalt:
        return cobalt;
      case CalculatorThemeId.sage:
        return sage;
    }
  }
}
