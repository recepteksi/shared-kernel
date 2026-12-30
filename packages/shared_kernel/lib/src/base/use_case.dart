import 'package:shared_kernel/src/result/result.dart';

/// One thing a person can do with the app. [Input] is `void` when it needs nothing.
abstract interface class UseCase<Input, Output> {
  /// Does it.
  Future<Result<Output>> call(Input input);
}
