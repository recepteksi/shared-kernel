import type { Failure } from '../failure/failure.js';
import type { Result } from '../result/result.js';

/** What came over the wire, as the domain knows it. It can fail: a server can send anything. */
export type Mapper<Dto, Domain, F = Failure> = (dto: Dto) => Result<Domain, F>;
