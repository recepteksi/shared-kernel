import 'package:shared_kernel/src/failure/failure.dart';
import 'package:shared_kernel/src/failure/failure_codes.dart';
import 'package:shared_kernel/src/result/result.dart';

/// Reads fields out of decoded JSON without trusting it: a wrong type is a failure that names the field.
extension type const JsonFields(Map<String, Object?> _json) {
  /// The field, which must be there and be a [T].
  Result<T> required<T extends Object>(String field) {
    final value = _read<T>(field);
    return value == null ? Err(Failure(FailureCodes.badResponse, field: field, cause: _json[field])) : Ok(value);
  }

  /// The field, or `null` when it is missing or not a [T].
  T? optional<T extends Object>(String field) => _read<T>(field);

  // JSON has one number type: a server that sends 5 for 5.0 is not wrong.
  T? _read<T extends Object>(String field) => switch (_json[field]) {
    final T value => value,
    final int number when T == double => number.toDouble() as T,
    _ => null,
  };
}
