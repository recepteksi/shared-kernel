import { Guard } from './guard.js';

/** Work done for the domain: mail, files, another API. Its callers get a `Result`, never a throw. */
export abstract class Service extends Guard {}
