/// Lightweight unit conversion presets for the `⇆` toolbar button.
class UnitConversionPreset {
  final String id;
  final String label;
  final String fromUnit;
  final String toUnit;
  final double Function(double) convert;

  const UnitConversionPreset({
    required this.id,
    required this.label,
    required this.fromUnit,
    required this.toUnit,
    required this.convert,
  });
}

class UnitConverter {
  static final List<UnitConversionPreset> presets = <UnitConversionPreset>[
    UnitConversionPreset(
      id: 'c_to_f',
      label: '°C → °F',
      fromUnit: '°C',
      toUnit: '°F',
      convert: (v) => (v * 9.0 / 5.0) + 32.0,
    ),
    UnitConversionPreset(
      id: 'f_to_c',
      label: '°F → °C',
      fromUnit: '°F',
      toUnit: '°C',
      convert: (v) => (v - 32.0) * 5.0 / 9.0,
    ),
    UnitConversionPreset(
      id: 'km_to_mi',
      label: 'km → mi',
      fromUnit: 'km',
      toUnit: 'mi',
      convert: (v) => v * 0.621371,
    ),
    UnitConversionPreset(
      id: 'kg_to_lb',
      label: 'kg → lb',
      fromUnit: 'kg',
      toUnit: 'lb',
      convert: (v) => v * 2.20462,
    ),
    UnitConversionPreset(
      id: 'cm_to_in',
      label: 'cm → in',
      fromUnit: 'cm',
      toUnit: 'in',
      convert: (v) => v * 0.393701,
    ),
  ];
}
