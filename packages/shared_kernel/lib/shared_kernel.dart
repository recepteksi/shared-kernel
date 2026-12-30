/// The small core every app shares.
///
/// * **Constants**: [Chars], [Numbers], [TimeUnits], [Patterns]
/// * **Outcomes**: [Result], [Failure], [FailureKind], [FailureCodes]
/// * **Building blocks**: [Entity], [ValueObject], [ReadModel], [UseCase], [Repository], [Service]
/// * **Ports** an app plugs its own adapters into: [KeyValueStore], [Logger], [Clock]
/// * **Design tokens**: [Spacing], [Radii], [TextSizes], [Motion], [contrastRatio]
library;

export 'src/base/entity.dart' show Entity;
export 'src/base/guard.dart' show Guard;
export 'src/base/mapper.dart' show Mapper;
export 'src/base/props_equality.dart' show PropsEquality;
export 'src/base/read_model.dart' show ReadModel;
export 'src/base/repository.dart' show Repository;
export 'src/base/request_mapper.dart' show RequestMapper;
export 'src/base/service.dart' show Service;
export 'src/base/use_case.dart' show UseCase;
export 'src/base/value_object.dart' show ValueObject;
export 'src/constants/chars.dart' show Chars;
export 'src/constants/numbers.dart' show Numbers;
export 'src/constants/patterns.dart' show Patterns;
export 'src/constants/radix.dart' show Radix;
export 'src/constants/time_units.dart' show TimeUnits;
export 'src/constants/url_schemes.dart' show UrlSchemes;
export 'src/design/breakpoints.dart' show Breakpoints;
export 'src/design/contrast.dart' show contrastRatio, hasReadableContrast;
export 'src/design/motion.dart' show Motion;
export 'src/design/neutral_colors.dart' show NeutralColors;
export 'src/design/opacities.dart' show Opacities;
export 'src/design/radii.dart' show Radii;
export 'src/design/spacing.dart' show Spacing;
export 'src/design/text_sizes.dart' show TextSizes;
export 'src/failure/failure.dart' show Failure;
export 'src/failure/failure_code.dart' show FailureCode;
export 'src/failure/failure_codes.dart' show FailureCodes;
export 'src/failure/failure_kind.dart' show FailureKind;
export 'src/failure/server_message.dart' show ServerMessage;
export 'src/json/json_fields.dart' show JsonFields;
export 'src/logging/log_level.dart' show LogLevel;
export 'src/logging/logger.dart' show Logger;
export 'src/logging/silent_logger.dart' show SilentLogger;
export 'src/result/result.dart' show Err, Ok, Result;
export 'src/storage/in_memory_key_value_store.dart' show InMemoryKeyValueStore;
export 'src/storage/key_value_store.dart' show KeyValueStore;
export 'src/storage/secure_store.dart' show SecureStore;
export 'src/time/clock.dart' show Clock;
export 'src/time/fixed_clock.dart' show FixedClock;
export 'src/time/system_clock.dart' show SystemClock;
export 'src/validators/contained_in.dart' show ContainedIn;
export 'src/validators/email_shape.dart' show EmailShape;
export 'src/validators/length_between.dart' show LengthBetween;
export 'src/validators/matches_pattern.dart' show MatchesPattern;
export 'src/validators/not_blank.dart' show NotBlank;
export 'src/validators/not_empty_list.dart' show NotEmptyList;
export 'src/validators/validator.dart' show Validator;
export 'src/validators/within_range.dart' show WithinRange;
