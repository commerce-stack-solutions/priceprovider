# services/platform (referenced, not copied)

The backend platform base modules are **not** stored in this repository:

- `cdf-plugin` (CDF codegen Gradle plugin)
- `commons`
- `corebusinessentities`
- `coreserviceapp`

They live in the central [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) repository under `commercecommons/services/platform/` and are referenced from [`services/applications/priceprovider/settings.gradle`](../applications/priceprovider/settings.gradle) via `projectDir` and `includeBuild`.

## Checkout layout

Default sibling checkout:

```text
<workspace>/
  commercecommons/   (base modules, shared guides & AI skills)
  priceprovider/     (this repo)
```

Alternatively, pass `-PcommerceStackPlatformDir=/path/to/commercecommons/services/platform` or set the `COMMERCE_STACK_PLATFORM_DIR` environment variable.

Do not copy platform code into this directory. Changes to platform modules belong in `commercecommons`.
