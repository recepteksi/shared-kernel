// GENERATED from spec/kernel.json by tool/generate.mjs. Do not edit: change the spec.

import { failureCode } from './failure-code.js';
import { FailureKind } from './failure-kind.js';

/**
 * The failure codes every app and server shares.
 * An app adds only what is its own, with `failureCode`, in one file.
 */
export const FailureCodes = {
  network: failureCode('network', FailureKind.network),
  timeout: failureCode('timeout', FailureKind.timeout, 504),
  cancelled: failureCode('cancelled', FailureKind.cancelled),
  unauthorized: failureCode('unauthorized', FailureKind.unauthorized, 401),
  sessionExpired: failureCode('session_expired', FailureKind.unauthorized, 401),
  invalidCredentials: failureCode('invalid_credentials', FailureKind.unauthorized, 401),
  signInCancelled: failureCode('sign_in_cancelled', FailureKind.cancelled),
  forbidden: failureCode('forbidden', FailureKind.forbidden, 403),
  readOnly: failureCode('read_only', FailureKind.forbidden, 403),
  permissionDenied: failureCode('permission_denied', FailureKind.forbidden),
  validation: failureCode('validation', FailureKind.validation, 400),
  required: failureCode('required', FailureKind.validation, 400),
  tooShort: failureCode('too_short', FailureKind.validation, 400),
  tooLong: failureCode('too_long', FailureKind.validation, 400),
  outOfRange: failureCode('out_of_range', FailureKind.validation, 400),
  invalidFormat: failureCode('invalid_format', FailureKind.validation, 400),
  invalidEmail: failureCode('invalid_email', FailureKind.validation, 400),
  weakPassword: failureCode('weak_password', FailureKind.validation, 400),
  invalidCode: failureCode('invalid_code', FailureKind.validation, 400),
  notFound: failureCode('not_found', FailureKind.notFound, 404),
  conflict: failureCode('conflict', FailureKind.conflict, 409),
  emailInUse: failureCode('email_in_use', FailureKind.conflict, 409),
  tooManyRequests: failureCode('too_many_requests', FailureKind.tooManyRequests, 429),
  server: failureCode('server', FailureKind.unavailable, 500),
  unavailable: failureCode('unavailable', FailureKind.unavailable, 503),
  badResponse: failureCode('bad_response', FailureKind.unavailable, 502),
  storageRead: failureCode('storage_read', FailureKind.storage),
  storageWrite: failureCode('storage_write', FailureKind.storage),
  unexpected: failureCode('unexpected', FailureKind.unexpected, 500),
} as const;
