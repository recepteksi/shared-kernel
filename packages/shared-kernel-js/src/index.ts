/**
 * The small core every app shares: constants, results and failures, building blocks, ports and design tokens.
 *
 * @packageDocumentation
 */
export { Entity } from './base/entity.js';
export { Guard } from './base/guard.js';
export type { Mapper, RequestMapper } from './base/mapper.js';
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
export type { FailureDetails } from './failure/failure.js';
export { FailureCode, failureCode } from './failure/failure-code.js';
export { FailureCodes } from './failure/failure-codes.js';
export { FailureKind } from './failure/failure-kind.js';
export { hasKey, isBlank, isBoolean, isFiniteNumber, isList, isNonEmptyString, isRecord, isString } from './guards/type-guards.js';
export { SystemClock } from './ports/clock.js';
export type { Clock } from './ports/clock.js';
export { FixedClock } from './ports/fixed-clock.js';
export { InMemoryKeyValueStore } from './ports/key-value-store.js';
export { EncryptedStore } from './ports/encrypted-store.js';
export { readFailed, writeFailed } from './ports/storage-failures.js';
export { SystemSecureStore } from './ports/system-secure-store.js';
export type { SecretBackend } from './ports/system-secure-store.js';
export { WebStorageStore } from './ports/web-storage-store.js';
export type { WebStorageLike } from './ports/web-storage-store.js';
export type { KeyValueStore, SecureStore } from './ports/key-value-store.js';
export { Logger, LogLevel } from './ports/logger.js';
export type { LogDetails } from './ports/logger.js';
export { SilentLogger } from './ports/silent-logger.js';
export { fail, flatMapResult, foldResult, getOrElse, isFail, isOk, mapFailure, mapResult, ok } from './result/result.js';
export type { Fail, Ok, Result } from './result/result.js';
