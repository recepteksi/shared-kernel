import { Guard } from './guard.js';

/** Data kept or fetched for the domain. Its callers get a `Result`, never a throw. */
export abstract class Repository extends Guard {}
