/// [text] while developing, and nothing in a release build, where a log or a crash report may leave the device and a
/// value can be a password.
String debugText(String Function() text) {
  var shown = '';
  assert(() {
    shown = text();
    return true;
  }(), 'only runs while developing');
  return shown;
}
