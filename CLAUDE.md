# CLAUDE.md

Public, MIT, two languages, six packages, one version per language. Read [CONTRIBUTING.md](CONTRIBUTING.md) first: it holds the rules
for what belongs here, how to change a value, and how a release happens.

- `npm run verify` runs every gate. Nothing is done while it is red.
- `spec/kernel.json` is the only place a constant, code or size is written. `node tool/generate.mjs` writes the rest.
- Dart and TypeScript move together.
- No app's name, code or data in here: it is public.
- Never publish by hand. Never create the packages, repository or tokens for the owner.
