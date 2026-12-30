import 'package:shared_kernel/src/storage/key_value_store.dart';

/// A [KeyValueStore] the system encrypts. A type of its own, so a token cannot be handed to a plain one.
abstract interface class SecureStore implements KeyValueStore {}
