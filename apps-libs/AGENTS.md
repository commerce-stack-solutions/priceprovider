# Shared Angular Libraries (`apps-libs/`)

Shared Angular library projects built from the `apps/priceprovider/` workspace:

- **`core`** (`apps-libs/core/`): foundational UI, service, and utility library.
- **`corebusiness`** (`apps-libs/corebusiness/`): reusable business-domain components and services; depends on `core`.

## Build Order

Run commands from `apps/priceprovider/`:

```bash
npm run ng -- build core
npm run ng -- build corebusiness
```

Always build `core` before `corebusiness`, and rebuild both before `npm run build` when library changes affect `pricemanager-app`.

## Guidelines

- Follow the Angular component, signal, zoneless change detection, and template rules in [apps/priceprovider/AGENTS.md](../apps/priceprovider/AGENTS.md) and the [Angular Components Skill](../.agents/skills/angular-components/SKILL.md).
- Export public symbols explicitly via each library's `src/public-api.ts`.
- Keep libraries reusable and app-agnostic: do not import from `apps/priceprovider/src/`.
- Reference docs: [Angular Development Guide](../apps/priceprovider/doc/020-development/010-development-guide.md) and [Component Documentation](../apps/priceprovider/doc/040-components/).
