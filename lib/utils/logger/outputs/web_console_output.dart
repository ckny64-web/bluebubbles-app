import 'package:logger/logger.dart';
import 'package:universal_html/html.dart' as html;

/// Writes warnings and errors to the browser console, as there is no log file on web
class WebConsoleOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    if (event.level.value < Level.warning.value) return;
    final text = event.lines.join('\n');
    event.level.value >= Level.error.value ? html.window.console.error(text) : html.window.console.warn(text);
  }
}
