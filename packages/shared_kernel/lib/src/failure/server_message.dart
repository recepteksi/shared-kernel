import 'package:meta/meta.dart';

/// What a server said about a failure in words a person can read, and the [language] it said them in.
///
/// Show it only when that is the language on screen; otherwise the app's own words for the code are better.
@immutable
final class ServerMessage {
  /// [text] in [language], an ISO 639-1 code such as `tr`.
  const ServerMessage(this.text, {required this.language});

  /// The sentence.
  final String text;

  /// The language of [text].
  final String language;

  @override
  bool operator ==(Object other) => other is ServerMessage && other.text == text && other.language == language;

  @override
  int get hashCode => Object.hash(text, language);

  @override
  String toString() => '$text ($language)';
}
