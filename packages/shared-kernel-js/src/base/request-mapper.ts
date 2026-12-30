/** What the domain asks, as the server wants to hear it. */
export type RequestMapper<Input, Dto> = (input: Input) => Dto;
