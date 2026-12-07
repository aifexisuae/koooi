# Design tokens v1

`tokens.json` is the single source for colour, spacing, radius, type scale, touch target and motion (doc 04, S1-12). v1 (7 Dec 2026) is a vibrant palette with blue as the base, from owner feedback; the final brand still needs owner approval.

```sh
node scripts/build-tokens.mjs          # regenerate outputs
node scripts/build-tokens.mjs --check  # CI: fails if outputs are stale or text contrast < 4.5:1
```

Outputs (committed, do not edit by hand):
- `apps/web/src/styles/tokens.css`: CSS variables `--k-*`
- `apps/mobile/lib/design/tokens.g.dart`: `KoooiTokens` constants

Wiring into the Flutter theme and Tailwind theme follows once the shell PRs are merged.
