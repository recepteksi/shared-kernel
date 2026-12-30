/**
 * The small core every app shares: constants, results and failures, building blocks, ports and design tokens.
 *
 * @packageDocumentation
 */
export { Entity } from './base/entity.js';
export { Guard } from './base/guard.js';
export type { Mapper } from './base/mapper.js';
export type { RequestMapper } from './base/request-mapper.js';
export { ReadModel } from './base/read-model.js';
export { Repository } from './base/repository.js';
export { Service } from './base/service.js';
export type { UseCase } from './base/use-case.js';
export type { Validator } from './base/validator.js';
export { containedIn, emailShape, lengthBetween, matchesPattern, notBlank, notEmptyList, withinRange } from './base/validators.js';
export { ValueObject } from './base/value-object.js';
export { Chars } from './constants/chars.js';
export { Numbers } from './constants/numbers.js';
export { Patterns } from './constants/patterns.js';
export { Radix } from './constants/radix.js';
export { TimeUnits } from './constants/time-units.js';
export { UrlSchemes } from './constants/url-schemes.js';
export { Breakpoints } from './design/breakpoints.js';
export { contrastRatio, hasReadableContrast } from './design/contrast.js';
export { Motion } from './design/motion.js';
export { NeutralColors } from './design/neutral-colors.js';
export { Opacities } from './design/opacities.js';
export { Radii } from './design/radii.js';
export { Spacing } from './design/spacing.js';
export { TextSizes } from './design/text-sizes.js';
export { Failure } from './failure/failure.js';
export type { FailureDetails } from './failure/failure-details.js';
export { FailureCode, failureCode } from './failure/failure-code.js';
export { FailureCodes } from './failure/failure-codes.js';
export { FailureKind } from './failure/failure-kind.js';
export { hasKey, isBlank, isBoolean, isFiniteNumber, isList, isNonEmptyString, isRecord, isString } from './guards/type-guards.js';
export type { LogDetails } from './logging/log-details.js';
export { LogLevel } from './logging/log-level.js';
export { Logger } from './logging/logger.js';
export { SilentLogger } from './logging/silent-logger.js';
export { fail, isFail } from './result/fail.js';
export type { Fail } from './result/fail.js';
export { isOk, ok } from './result/ok.js';
export type { Ok } from './result/ok.js';
export { flatMapResult, foldResult, getOrElse, mapFailure, mapResult } from './result/result.js';
export type { Result } from './result/result.js';
export { EncryptedStore } from './storage/encrypted-store.js';
export { InMemoryKeyValueStore } from './storage/in-memory-key-value-store.js';
export type { KeyValueStore } from './storage/key-value-store.js';
export type { SecretBackend } from './storage/secret-backend.js';
export type { SecureStore } from './storage/secure-store.js';
export { readFailed, writeFailed } from './storage/storage-failures.js';
export { SystemSecureStore } from './storage/system-secure-store.js';
export type { WebStorageLike } from './storage/web-storage-like.js';
export { WebStorageStore } from './storage/web-storage-store.js';
export type { Clock } from './time/clock.js';
export { FixedClock } from './time/fixed-clock.js';
export { SystemClock } from './time/system-clock.js';
