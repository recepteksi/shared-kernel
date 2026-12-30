import 'package:shared_kernel/src/result/result.dart';

/// What came over the wire, as the domain knows it. It can fail: a server can send anything.
abstract interface class Mapper<Dto, Domain> {
  /// [dto] in the domain's terms.
  Result<Domain> toDomain(Dto dto);
}

/// What the domain asks, as the server wants to hear it.
abstract interface class RequestMapper<Input, Dto> {
  /// [input] in the server's terms.
  Dto toDto(Input input);
}
