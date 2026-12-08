import 'dart:math' as math;

/// A single completed calculation saved to history.
class CalcHistoryItem {
  final String expression;
  final String result;

  const CalcHistoryItem({required this.expression, required this.result});
}

/// Pure-Dart expression engine for Aura Calc.
///
/// Supports full operator precedence (`+`, `−`, `×`, `÷`, `^`, `%`), nested
/// parentheses with smart `()` toggle, implicit multiplication (`2(3+4)`),
/// unary minus, sign toggle (`±`), square root (`√x`), scientific helpers
/// (`x²`, `1/x`, `π`, `sin`, `cos`, `tan`, `ln`), chained operations after `=`,
/// and floating-point precision cleanup (`0.1 + 0.2 == 0.3`).
class CalculatorEngine {
  String _expression = '';
  String _displayValue = '0';
  String _committedExpression = '';
  bool _justEvaluated = false;
  bool _autoEvaluate = false;
  bool _hasError = false;
  final List<CalcHistoryItem> _history = <CalcHistoryItem>[];

  String get expression => _justEvaluated
      ? formatExpressionWithCommas(_committedExpression)
      : (_autoEvaluate ? formatExpressionWithCommas(_expression) : '');
  String get displayValue => formatExpressionWithCommas(
    _hasError
        ? 'Error'
        : ((_justEvaluated || _autoEvaluate)
              ? (_displayValue.isEmpty ? '0' : _displayValue)
              : (_expression.isEmpty ? '0' : _expression)),
  );
  bool get hasError => _hasError;
  bool get justEvaluated => _justEvaluated;
  bool get autoEvaluate => _autoEvaluate;
  List<CalcHistoryItem> get history =>
      List<CalcHistoryItem>.unmodifiable(_history);

  /// Enables or disables automatic live result updates without pressing `=`.
  /// Defaults to `false`.
  void setAutoEvaluate(bool enabled) {
    if (_autoEvaluate == enabled) return;
    _autoEvaluate = enabled;
    if (!_justEvaluated && !_hasError) {
      _updateLivePreview();
    }
  }

  double? get numericValue =>
      double.tryParse(_displayValue.replaceAll(',', ''));

  static const Set<String> _binaryOps = {'+', '−', '×', '÷', '^'};

  /// Clears everything back to zero.
  void clearAll() {
    _expression = '';
    _committedExpression = '';
    _displayValue = '0';
    _justEvaluated = false;
    _hasError = false;
  }

  /// Appends a digit (`0`–`9`).
  void inputDigit(String digit) {
    if (_hasError || _justEvaluated) {
      _expression = digit;
      _committedExpression = '';
      _justEvaluated = false;
      _hasError = false;
      _updateLivePreview();
      return;
    }

    if (_expression == '0') {
      _expression = digit;
    } else if (_expression.endsWith(')') || _expression.endsWith('π')) {
      _expression = '$_expression×$digit';
    } else {
      // Prevent multiple leading zeros in a number token (e.g. "4+00").
      final lastToken = _extractTrailingNumber(_expression);
      if (lastToken == '0') {
        _expression = _expression.substring(0, _expression.length - 1) + digit;
      } else {
        _expression += digit;
      }
    }
    _updateLivePreview();
  }

  /// Appends a decimal point (`.`).
  void inputDecimal() {
    if (_hasError || _justEvaluated) {
      _expression = '0.';
      _committedExpression = '';
      _justEvaluated = false;
      _hasError = false;
      _updateLivePreview();
      return;
    }

    if (_expression.isEmpty) {
      _expression = '0.';
      _updateLivePreview();
      return;
    }

    final lastChar = _expression[_expression.length - 1];
    if (_binaryOps.contains(lastChar) || lastChar == '(') {
      _expression += '0.';
      _updateLivePreview();
      return;
    }
    if (lastChar == ')' || lastChar == 'π' || lastChar == '%') {
      _expression += '×0.';
      _updateLivePreview();
      return;
    }

    final lastToken = _extractTrailingNumber(_expression);
    if (!lastToken.contains('.')) {
      _expression += '.';
      _updateLivePreview();
    }
  }

  /// Appends a binary operator (`+`, `−`, `×`, `÷`, `^`).
  void inputOperator(String op) {
    if (_hasError) {
      clearAll();
      return;
    }

    if (_justEvaluated) {
      _expression = '$_displayValue$op';
      _committedExpression = '';
      _justEvaluated = false;
      _updateLivePreview();
      return;
    }

    if (_expression.isEmpty) {
      if (op == '−') {
        _expression = '−';
        _displayValue = _autoEvaluate ? '0' : '−';
      } else {
        _expression = '0$op';
        _updateLivePreview();
      }
      return;
    }

    final lastChar = _expression[_expression.length - 1];
    if (_binaryOps.contains(lastChar)) {
      // Allow unary minus after ×, ÷, ^, or (.
      if (op == '−' &&
          (lastChar == '×' || lastChar == '÷' || lastChar == '^')) {
        _expression += op;
      } else if (_expression.length >= 2 &&
          _binaryOps.contains(_expression[_expression.length - 2])) {
        _expression = _expression.substring(0, _expression.length - 2) + op;
      } else if (_expression.length == 1 && lastChar == '−') {
        if (op == '+') _expression = '';
      } else {
        _expression = _expression.substring(0, _expression.length - 1) + op;
      }
    } else if (lastChar == '(') {
      if (op == '−') {
        _expression += '−';
      }
    } else {
      if (lastChar == '.') {
        _expression = _expression.substring(0, _expression.length - 1);
      }
      _expression += op;
    }
    _updateLivePreview();
  }

  /// Smart parentheses `()` toggle matching modern mobile calculators.
  void inputParentheses() {
    if (_hasError) {
      clearAll();
    }
    if (_justEvaluated) {
      _expression = '(';
      _committedExpression = '';
      _justEvaluated = false;
      _updateLivePreview();
      return;
    }

    final openCount = '('.allMatches(_expression).length;
    final closeCount = ')'.allMatches(_expression).length;

    if (_expression.isEmpty) {
      _expression = '(';
      _updateLivePreview();
      return;
    }

    final lastChar = _expression[_expression.length - 1];
    final canClose =
        openCount > closeCount &&
        !_binaryOps.contains(lastChar) &&
        lastChar != '(';

    if (canClose) {
      _expression += ')';
    } else {
      if (_isDigit(lastChar) ||
          lastChar == ')' ||
          lastChar == 'π' ||
          lastChar == '%') {
        _expression += '×(';
      } else {
        _expression += '(';
      }
    }
    _updateLivePreview();
  }

  /// Appends percentage (`%`).
  void inputPercent() {
    if (_hasError) {
      clearAll();
      return;
    }
    if (_justEvaluated) {
      final val = numericValue;
      if (val != null) {
        final pct = val / 100.0;
        final formatted = formatNumber(pct);
        _committedExpression = '$_displayValue%=';
        _expression = formatted;
        _displayValue = formatted;
        _recordHistory(_committedExpression, formatted);
      }
      return;
    }
    if (_expression.isEmpty) return;
    final lastChar = _expression[_expression.length - 1];
    if (_isDigit(lastChar) || lastChar == ')' || lastChar == 'π') {
      _expression += '%';
      _updateLivePreview();
    }
  }

  /// Toggles the sign (`±`) of the current value or trailing number.
  void toggleSign() {
    if (_hasError) {
      clearAll();
      return;
    }

    if (_justEvaluated) {
      final val = numericValue;
      if (val != null) {
        final negated = val == 0 ? 0.0 : -val;
        final formatted = formatNumber(negated);
        _expression = formatted;
        _committedExpression = '';
        _displayValue = formatted;
        _justEvaluated = false;
      }
      return;
    }

    if (_expression.isEmpty) {
      _expression = '−';
      _displayValue = '−';
      return;
    }

    // Check if expression ends with `(-number)` or `(−number)` pattern.
    final wrappedMatch = RegExp(r'\([−-](\d+(?:\.\d+)?)\)$')
        .firstMatch(_expression);
    if (wrappedMatch != null) {
      _expression =
          _expression.substring(0, wrappedMatch.start) + wrappedMatch.group(1)!;
      _updateLivePreview();
      return;
    }

    // Leading negative number alone (supports both Unicode `−` and ASCII `-`).
    if (RegExp(r'^[−-]\d+(?:\.\d+)?$').hasMatch(_expression)) {
      _expression = _expression.substring(1);
      _updateLivePreview();
      return;
    }
    if (RegExp(r'^\d+(?:\.\d+)?$').hasMatch(_expression)) {
      _expression = '−$_expression';
      _updateLivePreview();
      return;
    }

    final numMatch = RegExp(r'(\d+(?:\.\d+)?)$').firstMatch(_expression);
    if (numMatch != null) {
      _expression =
          '${_expression.substring(0, numMatch.start)}(−${numMatch.group(1)})';
      _updateLivePreview();
    }
  }

  /// Applies square root (`√x`) to the current evaluated value or trailing term.
  void applySquareRoot() {
    if (_hasError) {
      clearAll();
      return;
    }

    final targetVal = _evaluateCurrentValue();
    if (targetVal == null) {
      _setError();
      return;
    }
    if (targetVal < 0) {
      _setError();
      return;
    }

    final root = math.sqrt(targetVal);
    final formatted = formatNumber(root);
    final sourceExpr = _justEvaluated
        ? _displayValue
        : (_expression.isEmpty ? '0' : _expression);
    _committedExpression = '√($sourceExpr)=';
    _expression = formatted;
    _displayValue = formatted;
    _justEvaluated = true;
    _hasError = false;
    _recordHistory(_committedExpression, formatted);
  }

  /// Applies a unary scientific function (`x²`, `1/x`, `sin`, `cos`, `tan`, `ln`).
  void applyScientific(String fn) {
    if (_hasError) {
      clearAll();
      return;
    }

    if (fn == 'π') {
      if (_justEvaluated) {
        _expression = 'π';
        _committedExpression = '';
        _justEvaluated = false;
      } else if (_expression.isEmpty || _expression == '0') {
        _expression = 'π';
      } else {
        final lastChar = _expression[_expression.length - 1];
        if (_isDigit(lastChar) || lastChar == ')' || lastChar == 'π') {
          _expression += '×π';
        } else {
          _expression += 'π';
        }
      }
      _updateLivePreview();
      return;
    }

    final value = _evaluateCurrentValue();
    if (value == null) {
      _setError();
      return;
    }

    double result;
    String label;
    final src = _justEvaluated
        ? _displayValue
        : (_expression.isEmpty ? '0' : _expression);

    switch (fn) {
      case 'x²':
        result = value * value;
        label = '($src)²=';
        break;
      case '1/x':
        if (value == 0) {
          _setError();
          return;
        }
        result = 1.0 / value;
        label = '1/($src)=';
        break;
      case 'sin':
        result = math.sin(value * math.pi / 180.0);
        label = 'sin($src°)=';
        break;
      case 'cos':
        result = math.cos(value * math.pi / 180.0);
        label = 'cos($src°)=';
        break;
      case 'tan':
        final rad = value * math.pi / 180.0;
        if (math.cos(rad).abs() < 1e-12) {
          _setError();
          return;
        }
        result = math.tan(rad);
        label = 'tan($src°)=';
        break;
      case 'ln':
        if (value <= 0) {
          _setError();
          return;
        }
        result = math.log(value);
        label = 'ln($src)=';
        break;
      default:
        return;
    }

    if (result.isNaN || result.isInfinite) {
      _setError();
      return;
    }

    final formatted = formatNumber(result);
    _committedExpression = label;
    _expression = formatted;
    _displayValue = formatted;
    _justEvaluated = true;
    _hasError = false;
    _recordHistory(label, formatted);
  }

  /// Deletes the last character (`⌫`).
  void backspace() {
    if (_hasError) {
      clearAll();
      return;
    }
    if (_justEvaluated) {
      // Allow editing the result directly.
      _expression = _displayValue;
      _committedExpression = '';
      _justEvaluated = false;
    }
    if (_expression.isEmpty) {
      _displayValue = '0';
      return;
    }
    _expression = _expression.substring(0, _expression.length - 1);
    if (_expression.isEmpty) {
      _displayValue = '0';
    } else {
      _updateLivePreview();
    }
  }

  /// Evaluates the current expression (`=`).
  void evaluate() {
    if (_hasError) {
      clearAll();
      return;
    }
    if (_expression.isEmpty) {
      _displayValue = '0';
      return;
    }
    if (_justEvaluated) {
      return;
    }

    // Auto-close any unclosed parentheses for graceful UX.
    var exprToEval = _expression;
    while (exprToEval.isNotEmpty &&
        _binaryOps.contains(exprToEval[exprToEval.length - 1])) {
      exprToEval = exprToEval.substring(0, exprToEval.length - 1);
    }
    if (exprToEval.isEmpty) {
      _displayValue = '0';
      return;
    }
    final openCount = '('.allMatches(exprToEval).length;
    final closeCount = ')'.allMatches(exprToEval).length;
    if (openCount > closeCount) {
      exprToEval = exprToEval + (')' * (openCount - closeCount));
    }

    final val = evaluateExpression(exprToEval);
    if (val == null || val.isNaN || val.isInfinite) {
      _setError();
      return;
    }

    final formatted = formatNumber(val);
    _committedExpression = '$exprToEval=';
    _expression = formatted;
    _displayValue = formatted;
    _justEvaluated = true;
    _hasError = false;
    _recordHistory(_committedExpression, formatted);
  }

  /// Recalls a value from history into the current calculator state.
  void recallHistory(CalcHistoryItem item) {
    _expression = item.result.replaceAll(',', '');
    _committedExpression = item.expression.replaceAll(',', '');
    _displayValue = item.result.replaceAll(',', '');
    _justEvaluated = true;
    _hasError = false;
  }

  /// Clears saved history.
  void clearHistory() {
    _history.clear();
  }

  /// Sets a converted value directly into the display.
  void setResultValue(double value, String label) {
    final formatted = formatNumber(value);
    _committedExpression = label;
    _expression = formatted;
    _displayValue = formatted;
    _justEvaluated = true;
    _hasError = false;
    _recordHistory(label, formatted);
  }

  double? _evaluateCurrentValue() {
    if (_justEvaluated) {
      return double.tryParse(_displayValue.replaceAll(',', ''));
    }
    if (_expression.isEmpty) return 0.0;
    return evaluateExpression(_autoComplete(_expression));
  }

  String _autoComplete(String expr) {
    var s = expr;
    while (s.isNotEmpty && _binaryOps.contains(s[s.length - 1])) {
      s = s.substring(0, s.length - 1);
    }
    final openCount = '('.allMatches(s).length;
    final closeCount = ')'.allMatches(s).length;
    if (openCount > closeCount) {
      s = s + (')' * (openCount - closeCount));
    }
    return s;
  }

  void _updateLivePreview() {
    if (!_autoEvaluate) {
      _displayValue = _expression.isEmpty ? '0' : _expression;
      return;
    }
    if (_expression.isEmpty) {
      _displayValue = '0';
      return;
    }
    final previewExpr = _autoComplete(_expression);
    if (previewExpr.isEmpty) {
      _displayValue = '0';
      return;
    }
    final val = evaluateExpression(previewExpr);
    if (val != null && !val.isNaN && !val.isInfinite) {
      _displayValue = formatNumber(val);
    }
  }

  void _setError() {
    _hasError = true;
    _displayValue = 'Error';
    _justEvaluated = false;
  }

  void _recordHistory(String expr, String res) {
    final fmtExpr = formatExpressionWithCommas(expr);
    final fmtRes = formatExpressionWithCommas(res);
    if (_history.isNotEmpty &&
        _history.first.expression == fmtExpr &&
        _history.first.result == fmtRes) {
      return;
    }
    _history.insert(0, CalcHistoryItem(expression: fmtExpr, result: fmtRes));
    if (_history.length > 25) {
      _history.removeLast();
    }
  }

  static String _extractTrailingNumber(String expr) {
    final m = RegExp(r'(\d*\.?\d*)$').firstMatch(expr);
    return m?.group(1) ?? '';
  }

  static bool _isDigit(String ch) {
    final code = ch.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  /// Inserts thousands commas into the integer part of a numeric token.
  static String addThousandsCommas(String numText) {
    if (numText.contains('e') || numText.contains('E')) return numText;
    var sign = '';
    var body = numText;
    if (body.startsWith('-') || body.startsWith('−')) {
      sign = body[0];
      body = body.substring(1);
    }
    final dotIndex = body.indexOf('.');
    final intPart = dotIndex == -1 ? body : body.substring(0, dotIndex);
    final fracPart = dotIndex == -1 ? '' : body.substring(dotIndex);
    if (intPart.length <= 3) return numText;

    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(intPart[i]);
    }
    return '$sign$buf$fracPart';
  }

  /// Adds thousands commas to every numeric token inside a display expression.
  static String formatExpressionWithCommas(String raw) {
    if (raw.isEmpty || raw == 'Error') return raw;
    return raw.replaceAllMapped(
      RegExp(r'\d+(?:\.\d*)?(?:[eE][+-]?\d+)?'),
      (m) => addThousandsCommas(m.group(0)!),
    );
  }

  /// Formats a double cleanly without floating-point noise.
  static String formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value.abs() < 1e-12) return '0';

    // Clean floating-point representation artifacts like 0.30000000000000004.
    final rounded = double.parse(value.toStringAsPrecision(12));
    if (rounded.abs() >= 1e12 || (rounded.abs() > 0 && rounded.abs() < 1e-7)) {
      return rounded
          .toStringAsExponential(5)
          .replaceFirst(RegExp(r'\.?0+e'), 'e');
    }

    if (rounded == rounded.truncateToDouble()) {
      return rounded.toInt().toString();
    }

    var text = rounded.toString();
    if (text.contains('.') && !text.contains('e') && !text.contains('E')) {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      text = text.replaceFirst(RegExp(r'\.$'), '');
    }
    return text;
  }

  /// Evaluates a math expression string using RegExp tokenization and a flat
  /// Shunting-Yard evaluator (no nested while loops or mutable parser fields,
  /// ensuring 100% identical behavior in Dart VM and the D4rt AST interpreter).
  static double? evaluateExpression(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      final normalized = raw
          .replaceAll(',', '')
          .replaceAll(' ', '')
          .replaceAll('−', '-')
          .replaceAll('×', '*')
          .replaceAll('÷', '/');
      if (normalized.isEmpty) return null;

      // 1. Tokenize via RegExp and insert implicit `*` where needed.
      final rawTokens = <String>[];
      var consumedLen = 0;
      for (final m in RegExp(
        r'\d+(?:\.\d*)?|\.\d+|[+\-*/^()%π]',
      ).allMatches(normalized)) {
        final t = m.group(0)!;
        if (t == '.') return null;
        consumedLen = consumedLen + t.length;
        rawTokens.add(t);
      }
      if (consumedLen != normalized.length || rawTokens.isEmpty) {
        return null;
      }

      final tokens = <String>[];
      var prev = '';
      for (final tok in rawTokens) {
        if (prev.isNotEmpty) {
          final prevEndsValue =
              prev == ')' || prev == 'π' || prev == '%' || _isNumberToken(prev);
          final tokStartsValue =
              tok == '(' || tok == 'π' || _isNumberToken(tok);
          if (prevEndsValue && tokStartsValue) {
            tokens.add('*');
          }
        }
        tokens.add(tok);
        prev = tok;
      }

      // 2. Evaluate tokens with operator & value stacks (Shunting-Yard).
      // Stack-draining loops live in dedicated static helpers and use explicit
      // length/index access (avoiding `.last`/`.first` fast-compiler bailouts).
      final values = <double>[];
      final ops = <String>[];
      var expectOperand = true;

      for (final tok in tokens) {
        if (tok == 'π') {
          if (!expectOperand) return null;
          values.add(math.pi);
          expectOperand = false;
        } else if (_isNumberToken(tok)) {
          if (!expectOperand) return null;
          final parsed = double.tryParse(tok);
          if (parsed == null) return null;
          values.add(parsed);
          expectOperand = false;
        } else if (tok == '(') {
          if (!expectOperand) return null;
          ops.add('(');
          expectOperand = true;
        } else if (tok == ')') {
          if (expectOperand) return null;
          if (!_drainUntilOpenParen(values, ops)) return null;
          expectOperand = false;
        } else if (tok == '%') {
          if (expectOperand || values.length == 0) return null;
          final a = values.removeLast();
          values.add(a / 100.0);
          expectOperand = false;
        } else if (tok == '+' ||
            tok == '-' ||
            tok == '*' ||
            tok == '/' ||
            tok == '^') {
          String op = tok;
          if (expectOperand) {
            if (tok == '-') {
              op = 'u-';
            } else if (tok == '+') {
              op = 'u+';
            } else {
              return null;
            }
          }
          if (!_drainHigherPrecedence(values, ops, op)) return null;
          ops.add(op);
          expectOperand = true;
        } else {
          return null;
        }
      }

      if (expectOperand) return null;
      if (!_drainRemainingOps(values, ops)) return null;
      if (values.length != 1) return null;
      return values[0];
    } catch (_) {
      return null;
    }
  }

  static int _opPrecedence(String op) {
    if (op == '+' || op == '-') return 1;
    if (op == '*' || op == '/') return 2;
    if (op == 'u-' || op == 'u+') return 3;
    if (op == '^') return 4;
    return 0;
  }

  static bool _isRightAssoc(String op) {
    return op == '^' || op == 'u-' || op == 'u+';
  }

  static bool _applyTopOp(List<double> values, List<String> ops) {
    if (ops.length == 0) return false;
    final op = ops.removeLast();
    if (op == 'u-') {
      if (values.length == 0) return false;
      final a = values.removeLast();
      values.add(-a);
      return true;
    }
    if (op == 'u+') {
      return values.length > 0;
    }
    if (values.length < 2) return false;
    final right = values.removeLast();
    final left = values.removeLast();
    if (op == '+') {
      values.add(left + right);
    } else if (op == '-') {
      values.add(left - right);
    } else if (op == '*') {
      values.add(left * right);
    } else if (op == '/') {
      if (right == 0) return false;
      values.add(left / right);
    } else if (op == '^') {
      values.add(math.pow(left, right).toDouble());
    } else {
      return false;
    }
    return true;
  }

  static bool _drainUntilOpenParen(List<double> values, List<String> ops) {
    while (ops.length > 0) {
      if (ops[ops.length - 1] == '(') {
        ops.removeLast();
        return true;
      }
      if (!_applyTopOp(values, ops)) return false;
    }
    return false;
  }

  static bool _drainHigherPrecedence(
    List<double> values,
    List<String> ops,
    String nextOp,
  ) {
    final p = _opPrecedence(nextOp);
    final rightAssoc = _isRightAssoc(nextOp);
    while (ops.length > 0 && ops[ops.length - 1] != '(') {
      final topP = _opPrecedence(ops[ops.length - 1]);
      if ((rightAssoc && topP > p) || (!rightAssoc && topP >= p)) {
        if (!_applyTopOp(values, ops)) return false;
      } else {
        return true;
      }
    }
    return true;
  }

  static bool _drainRemainingOps(List<double> values, List<String> ops) {
    while (ops.length > 0) {
      if (ops[ops.length - 1] == '(') return false;
      if (!_applyTopOp(values, ops)) return false;
    }
    return true;
  }

  static bool _isNumberToken(String tok) {
    if (tok.isEmpty) return false;
    final code = tok.codeUnitAt(0);
    return (code >= 48 && code <= 57) || tok[0] == '.';
  }
}
