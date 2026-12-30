import 'package:shared_kernel/shared_kernel.dart';

/// What a store answers when it could not be read.
Failure readFailed(Object error) => Failure(FailureCodes.storageRead, cause: error);

/// What a store answers when it could not be written.
Failure writeFailed(Object error) => Failure(FailureCodes.storageWrite, cause: error);
