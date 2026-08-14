import 'dart:io';

/// Thin wrapper around stdin/stdout so `main.dart` stays focused on flow,
/// not on repetitive prompt/parse boilerplate.
class ConsoleIO {
  String prompt(String label) {
    stdout.write('$label: ');
    return stdin.readLineSync()?.trim() ?? '';
  }

  /// Prompts repeatedly until the user enters a valid integer within
  /// [min]..[max] (inclusive).
  int promptInt(String label, {int? min, int? max}) {
    while (true) {
      final input = prompt(label);
      final value = int.tryParse(input);
      if (value == null) {
        println('Please enter a valid whole number.');
        continue;
      }
      if (min != null && value < min) {
        println('Please enter a number >= $min.');
        continue;
      }
      if (max != null && value > max) {
        println('Please enter a number <= $max.');
        continue;
      }
      return value;
    }
  }

  /// Prompts repeatedly until the user enters a valid double within
  /// [min]..[max] (inclusive).
  double promptDouble(String label, {double? min, double? max}) {
    while (true) {
      final input = prompt(label);
      final value = double.tryParse(input);
      if (value == null) {
        println('Please enter a valid number.');
        continue;
      }
      if (min != null && value < min) {
        println('Please enter a number >= $min.');
        continue;
      }
      if (max != null && value > max) {
        println('Please enter a number <= $max.');
        continue;
      }
      return value;
    }
  }

  void println([String text = '']) => stdout.writeln(text);

  void printDivider() => println('-' * 50);
}
