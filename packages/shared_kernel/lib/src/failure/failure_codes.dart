// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

import 'package:shared_kernel/src/failure/failure_code.dart';
import 'package:shared_kernel/src/failure/failure_kind.dart';

/// The failure codes every app and server shares.
///
/// An app adds only what is its own, as a [FailureCode], in one file.
abstract final class FailureCodes {
  /// `network`.
  static const FailureCode network = FailureCode('network', FailureKind.network);

  /// `timeout`, HTTP 504.
  static const FailureCode timeout = FailureCode('timeout', FailureKind.timeout, httpStatus: 504);

  /// `cancelled`.
  static const FailureCode cancelled = FailureCode('cancelled', FailureKind.cancelled);

  /// `unauthorized`, HTTP 401.
  static const FailureCode unauthorized = FailureCode('unauthorized', FailureKind.unauthorized, httpStatus: 401);

  /// `session_expired`, HTTP 401.
  static const FailureCode sessionExpired = FailureCode('session_expired', FailureKind.unauthorized, httpStatus: 401);

  /// `invalid_credentials`, HTTP 401.
  static const FailureCode invalidCredentials = FailureCode(
    'invalid_credentials',
    FailureKind.unauthorized,
    httpStatus: 401,
  );

  /// `sign_in_cancelled`.
  static const FailureCode signInCancelled = FailureCode('sign_in_cancelled', FailureKind.cancelled);

  /// `forbidden`, HTTP 403.
  static const FailureCode forbidden = FailureCode('forbidden', FailureKind.forbidden, httpStatus: 403);

  /// `read_only`, HTTP 403.
  static const FailureCode readOnly = FailureCode('read_only', FailureKind.forbidden, httpStatus: 403);

  /// `permission_denied`.
  static const FailureCode permissionDenied = FailureCode('permission_denied', FailureKind.forbidden);

  /// `validation`, HTTP 400.
  static const FailureCode validation = FailureCode('validation', FailureKind.validation, httpStatus: 400);

  /// `required`, HTTP 400.
  static const FailureCode required = FailureCode('required', FailureKind.validation, httpStatus: 400);

  /// `too_short`, HTTP 400.
  static const FailureCode tooShort = FailureCode('too_short', FailureKind.validation, httpStatus: 400);

  /// `too_long`, HTTP 400.
  static const FailureCode tooLong = FailureCode('too_long', FailureKind.validation, httpStatus: 400);

  /// `out_of_range`, HTTP 400.
  static const FailureCode outOfRange = FailureCode('out_of_range', FailureKind.validation, httpStatus: 400);

  /// `invalid_format`, HTTP 400.
  static const FailureCode invalidFormat = FailureCode('invalid_format', FailureKind.validation, httpStatus: 400);

  /// `invalid_email`, HTTP 400.
  static const FailureCode invalidEmail = FailureCode('invalid_email', FailureKind.validation, httpStatus: 400);

  /// `weak_password`, HTTP 400.
  static const FailureCode weakPassword = FailureCode('weak_password', FailureKind.validation, httpStatus: 400);

  /// `invalid_code`, HTTP 400.
  static const FailureCode invalidCode = FailureCode('invalid_code', FailureKind.validation, httpStatus: 400);

  /// `not_found`, HTTP 404.
  static const FailureCode notFound = FailureCode('not_found', FailureKind.notFound, httpStatus: 404);

  /// `conflict`, HTTP 409.
  static const FailureCode conflict = FailureCode('conflict', FailureKind.conflict, httpStatus: 409);

  /// `email_in_use`, HTTP 409.
  static const FailureCode emailInUse = FailureCode('email_in_use', FailureKind.conflict, httpStatus: 409);

  /// `too_many_requests`, HTTP 429.
  static const FailureCode tooManyRequests = FailureCode(
    'too_many_requests',
    FailureKind.tooManyRequests,
    httpStatus: 429,
  );

  /// `server`, HTTP 500.
  static const FailureCode server = FailureCode('server', FailureKind.unavailable, httpStatus: 500);

  /// `unavailable`, HTTP 503.
  static const FailureCode unavailable = FailureCode('unavailable', FailureKind.unavailable, httpStatus: 503);

  /// `bad_response`, HTTP 502.
  static const FailureCode badResponse = FailureCode('bad_response', FailureKind.unavailable, httpStatus: 502);

  /// `storage_read`.
  static const FailureCode storageRead = FailureCode('storage_read', FailureKind.storage);

  /// `storage_write`.
  static const FailureCode storageWrite = FailureCode('storage_write', FailureKind.storage);

  /// `unexpected`, HTTP 500.
  static const FailureCode unexpected = FailureCode('unexpected', FailureKind.unexpected, httpStatus: 500);

  /// The shared code a server or a file calls [value]; null when it is none of them.
  static FailureCode? named(String? value) => _byValue[value];

  static final Map<String, FailureCode> _byValue = {for (final code in values) code.value: code};

  /// Every shared code.
  static const List<FailureCode> values = <FailureCode>[
    network,
    timeout,
    cancelled,
    unauthorized,
    sessionExpired,
    invalidCredentials,
    signInCancelled,
    forbidden,
    readOnly,
    permissionDenied,
    validation,
    required,
    tooShort,
    tooLong,
    outOfRange,
    invalidFormat,
    invalidEmail,
    weakPassword,
    invalidCode,
    notFound,
    conflict,
    emailInUse,
    tooManyRequests,
    server,
    unavailable,
    badResponse,
    storageRead,
    storageWrite,
    unexpected,
  ];
}
