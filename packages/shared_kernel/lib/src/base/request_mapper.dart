/// What the domain asks, as the server wants to hear it.
abstract interface class RequestMapper<Input, Dto> {
  /// [input] in the server's terms.
  Dto toDto(Input input);
}
