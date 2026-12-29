# apps-libs — Agent Rules

The shared Angular libraries (`core`, `corebusiness`) live in the sibling repository `commercecommons/apps-libs/`.

- Never copy library source code back into `priceprovider/apps-libs/`.
- Build `core` and `corebusiness` in `../../commercecommons/apps-libs` (`npm ci && npm run build`) before building or testing `apps/priceprovider`.
- Make library changes in `../../commercecommons/apps-libs/` via a dedicated PR in `commerce-stack-solutions/commercecommons`.
- See `../../commercecommons/apps-libs/AGENTS.md` for shared library rules.
