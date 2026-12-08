import '../lib/engine/calculator_engine.dart';
import '../lib/engine/unit_converter.dart';

void main() {
  void assertEqual(Object? actual, Object? expected, String label) {
    if (actual != expected) {
      throw AssertionError('[$label] expected "$expected", got "$actual"');
    }
  }

  // 1. Initial default state: 0 with no intro calculation
  {
    final calc = CalculatorEngine();
    assertEqual(calc.expression, '', 'initial expression empty');
    assertEqual(calc.displayValue, '0', 'initial result is 0');
    assertEqual(calc.history.isEmpty, true, 'initial history empty');
  }

  // 2. Basic arithmetic & operator precedence: 4 + 2 × 3 = 10
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('4');
    calc.inputOperator('+');
    calc.inputDigit('2');
    calc.inputOperator('×');
    calc.inputDigit('3');
    calc.evaluate();
    assertEqual(calc.expression, '4+2×3=', 'precedence expression');
    assertEqual(calc.displayValue, '10', 'precedence result');
  }

  // 3. Parentheses & implicit multiplication: 2(3+4) = 14
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('2');
    calc.inputParentheses();
    calc.inputDigit('3');
    calc.inputOperator('+');
    calc.inputDigit('4');
    calc.inputParentheses();
    calc.evaluate();
    assertEqual(calc.displayValue, '14', 'parentheses implicit multiply');
  }

  // 4. Floating point precision: 0.1 + 0.2 = 0.3
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('0');
    calc.inputDecimal();
    calc.inputDigit('1');
    calc.inputOperator('+');
    calc.inputDigit('0');
    calc.inputDecimal();
    calc.inputDigit('2');
    calc.evaluate();
    assertEqual(calc.displayValue, '0.3', '0.1 + 0.2 precision');
  }

  // 5. Chained calculation after '=': 4 + 1 = 5, + 3 = 8, then × 4 = 32
  {
    final calc = CalculatorEngine();
    calc.inputDigit('4');
    calc.inputOperator('+');
    calc.inputDigit('1');
    calc.evaluate();
    assertEqual(calc.displayValue, '5', 'first calc');
    calc.inputOperator('+');
    calc.inputDigit('3');
    calc.evaluate();
    assertEqual(calc.displayValue, '8', 'chained add');
    calc.inputOperator('×');
    calc.inputDigit('4');
    calc.evaluate();
    assertEqual(calc.displayValue, '32', 'chained multiply');
  }

  // 6. Sign toggle (±) and Square Root (√x)
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('2');
    calc.inputDigit('5');
    calc.applySquareRoot();
    assertEqual(calc.displayValue, '5', 'sqrt(25)');
    calc.toggleSign();
    assertEqual(calc.displayValue, '-5', 'toggle sign on 5');
    assertEqual(calc.expression, '', 'top line hidden while editing');
    calc.toggleSign();
    assertEqual(calc.displayValue, '5', 'toggle sign back to 5');
    assertEqual(calc.expression, '', 'top line stays empty before equals');
  }

  // 7. Percentage: 50% of 200 -> 200 × 50% = 100
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('2');
    calc.inputDigit('0');
    calc.inputDigit('0');
    calc.inputOperator('×');
    calc.inputDigit('5');
    calc.inputDigit('0');
    calc.inputPercent();
    assertEqual(calc.expression, '', 'no top expression before equals');
    assertEqual(calc.displayValue, '200×50%', 'big text shows live expression');
    calc.evaluate();
    assertEqual(
      calc.expression,
      '200×50%=',
      'top line shows input after equals',
    );
    assertEqual(calc.displayValue, '100', 'percent calculation');
  }

  // 8. Division by zero returns Error and recovers cleanly
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('9');
    calc.inputOperator('÷');
    calc.inputDigit('0');
    calc.evaluate();
    assertEqual(calc.hasError, true, 'div by zero error flag');
    assertEqual(calc.displayValue, 'Error', 'div by zero display');
    calc.inputDigit('7');
    assertEqual(calc.hasError, false, 'recovers on digit');
    assertEqual(calc.displayValue, '7', 'display after recovery');
  }

  // 9. Backspace edits digits cleanly
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('1');
    calc.inputDigit('2');
    calc.inputDigit('3');
    calc.backspace();
    assertEqual(calc.displayValue, '12', 'backspace once');
    calc.backspace();
    calc.backspace();
    assertEqual(calc.displayValue, '0', 'backspace to zero');
  }

  // 10. Scientific helpers: x² and sin(30°)
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    calc.inputDigit('6');
    calc.applyScientific('x²');
    assertEqual(calc.displayValue, '36', '6 squared');
    calc.clearAll();
    calc.inputDigit('3');
    calc.inputDigit('0');
    calc.applyScientific('sin');
    assertEqual(calc.displayValue, '0.5', 'sin(30 deg)');
  }

  // 11. Unit conversion preset: 100°C -> 212°F
  {
    final cToF = UnitConverter.presets.firstWhere((p) => p.id == 'c_to_f');
    assertEqual(
      CalculatorEngine.formatNumber(cToF.convert(100)),
      '212',
      '100 C to F',
    );
  }

  // 12. History records and recalls
  {
    final calc = CalculatorEngine();
    calc.clearHistory();
    calc.clearAll();
    calc.inputDigit('8');
    calc.inputOperator('×');
    calc.inputDigit('9');
    calc.evaluate();
    assertEqual(calc.history.length, 1, 'history count');
    assertEqual(calc.history.first.result, '72', 'history result');
    calc.clearAll();
    calc.recallHistory(calc.history.first);
    assertEqual(calc.displayValue, '72', 'history recall');
  }

  // 13. Thousands comma formatting + iOS-style big-text typing until equals
  {
    final calc = CalculatorEngine();
    calc.clearAll();
    for (final ch in ['1', '0', '0', '0']) {
      calc.inputDigit(ch);
    }
    assertEqual(calc.expression, '', 'top line blank while typing');
    assertEqual(calc.displayValue, '1,000', 'live comma typing 1,000');
    calc.inputOperator('+');
    for (final ch in ['2', '5', '0', '0']) {
      calc.inputDigit(ch);
    }
    calc.inputDecimal();
    calc.inputDigit('5');
    assertEqual(calc.expression, '', 'still blank before equals');
    assertEqual(
      calc.displayValue,
      '1,000+2,500.5',
      'big text shows full input',
    );
    calc.evaluate();
    assertEqual(
      calc.expression,
      '1,000+2,500.5=',
      'top line shows input after equals',
    );
    assertEqual(calc.displayValue, '3,500.5', 'big text switches to result');
    calc.backspace();
    calc.backspace();
    assertEqual(calc.expression, '', 'top line clears when editing result');
    assertEqual(calc.displayValue, '3,500', 'backspace across formatted value');
  }

  // 14. Auto-evaluate toggle: OFF by default, live chained updates when ON
  {
    final calc = CalculatorEngine();
    assertEqual(calc.autoEvaluate, false, 'autoEvaluate off by default');
    calc.clearAll();
    calc.inputDigit('5');
    calc.inputDigit('0');
    calc.inputDigit('0');
    calc.inputOperator('×');
    calc.inputDigit('2');
    calc.inputDigit('0');
    calc.inputDigit('0');
    assertEqual(calc.expression, '', 'first calc has blank top before =');
    assertEqual(calc.displayValue, '500×200', 'first calc in big text');
    calc.evaluate();
    assertEqual(calc.expression, '500×200=', 'top line shows first calc');
    assertEqual(calc.displayValue, '100,000', 'big text shows first result');

    // With autoEvaluate OFF (default), chaining +500 stays in big text until =
    calc.inputOperator('+');
    calc.inputDigit('5');
    calc.inputDigit('0');
    calc.inputDigit('0');
    assertEqual(calc.expression, '', 'auto-eval off keeps top blank');
    assertEqual(
      calc.displayValue,
      '100,000+500',
      'auto-eval off shows chained input in big text without auto result',
    );
    calc.evaluate();
    assertEqual(calc.expression, '100,000+500=', 'committed with =');
    assertEqual(calc.displayValue, '100,500', 'result after =');

    // Enable autoEvaluate: next chained op shows on top & updates result live
    calc.setAutoEvaluate(true);
    assertEqual(calc.autoEvaluate, true, 'autoEvaluate turned on');
    calc.inputOperator('+');
    assertEqual(calc.expression, '100,500+', 'chained op shown on top');
    assertEqual(calc.displayValue, '100,500', 'result preserved on operator');
    calc.inputDigit('5');
    assertEqual(calc.expression, '100,500+5', 'top updates as user types');
    assertEqual(calc.displayValue, '100,505', 'big result auto-updates live');
    calc.inputDigit('0');
    calc.inputDigit('0');
    assertEqual(calc.expression, '100,500+500', 'top shows full chained op');
    assertEqual(
      calc.displayValue,
      '101,000',
      'big result auto-updates to 101,000',
    );
    calc.backspace();
    assertEqual(calc.expression, '100,500+50', 'chained backspace updates top');
    assertEqual(
      calc.displayValue,
      '100,550',
      'chained backspace live-updates result',
    );

    // Toggling autoEvaluate OFF mid-chain switches cleanly back to raw input
    calc.setAutoEvaluate(false);
    assertEqual(calc.expression, '', 'toggling off clears top live expr');
    assertEqual(
      calc.displayValue,
      '100,500+50',
      'toggling off returns unfinished input to big text',
    );
    calc.evaluate();
    assertEqual(calc.expression, '100,500+50=', 'final equals commits');
    assertEqual(calc.displayValue, '100,550', 'final result');

    // Fresh calculation with autoEvaluate ON: default 0, typing shows on top
    // and live result auto-updates from 0 -> 1 -> 2 -> 7 immediately
    calc.clearAll();
    calc.setAutoEvaluate(true);
    assertEqual(calc.expression, '', 'auto mode default top is empty');
    assertEqual(calc.displayValue, '0', 'auto mode default output is 0');
    calc.inputDigit('1');
    assertEqual(calc.expression, '1', 'auto mode typing 1 shows on top');
    assertEqual(calc.displayValue, '1', 'auto mode 0 changes to 1');
    calc.inputOperator('+');
    assertEqual(calc.expression, '1+', 'auto mode typing + shows on top');
    assertEqual(calc.displayValue, '1', 'auto mode holds 1 on trailing +');
    calc.inputDigit('1');
    assertEqual(calc.expression, '1+1', 'auto mode typing 1+1 shows on top');
    assertEqual(calc.displayValue, '2', 'auto mode auto-updates 1+1 to 2');
    calc.inputOperator('+');
    calc.inputDigit('5');
    assertEqual(calc.expression, '1+1+5', 'auto mode continues on top');
    assertEqual(calc.displayValue, '7', 'auto mode continues live result to 7');
  }

  print('All 14 calculator engine verification checks passed!');
}
