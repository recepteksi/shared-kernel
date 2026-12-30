# Changelog

## 0.1.2

- `guard` keeps its promise when `toFailure` throws too: the answer is `unexpected`, and both throws are logged.
- Two different regular expressions, URLs or other objects that hide what they hold are no longer equal inside a value object or a read model.
- Each type has a file of its own. Nothing to change in an app.

## 0.1.1

- `Failure.fromHttpStatus`: only 400 and 422 are `validation`; a 4xx nobody expected is `unexpected`.
- `hasKey` works before Safari 15.4 and Chrome 93.

## 0.1.0

- First release: constants, results, failures, building blocks, ports, guards and design tokens.
