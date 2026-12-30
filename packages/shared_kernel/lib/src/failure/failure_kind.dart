// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

/// What went wrong, in the few ways a screen can answer it.
///
/// Switch over it: a new kind is then a compile error wherever words are chosen.
enum FailureKind {
  /// The device could not reach the server at all.
  network,

  /// The server did not answer in time.
  timeout,

  /// The person, or the app, stopped it. Usually shown as nothing.
  cancelled,

  /// Nobody is signed in, or the session is over.
  unauthorized,

  /// Signed in, but not allowed to do this.
  forbidden,

  /// The input was refused; `field` may name which one.
  validation,

  /// The thing asked for does not exist, or no longer does.
  notFound,

  /// It clashes with what is already there.
  conflict,

  /// Too many tries in a short time: wait, then try again.
  tooManyRequests,

  /// The server, or a service behind it, is down or broken.
  unavailable,

  /// The device's own storage could not be read or written.
  storage,

  /// Nothing above fits. Always the last resort, and always worth a log line.
  unexpected,
}
