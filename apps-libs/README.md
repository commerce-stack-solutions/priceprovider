# apps-libs (referenced, not copied)

The shared Angular base libraries (`core` and `corebusiness`) are **not** stored in this repository. They live in [`commercecommons/apps-libs/`](https://github.com/commerce-stack-solutions/commercecommons/tree/develop/apps-libs) and are consumed by `apps/priceprovider` as `file:` dependencies (`../../../commercecommons/apps-libs/dist/core` and `../../../commercecommons/apps-libs/dist/corebusiness`) with `preserveSymlinks: true` in `angular.json`.

## Local build order

```bash
cd ../commercecommons/apps-libs
npm ci && npm run build

cd ../../priceprovider/apps/priceprovider
npm ci && npm run build
```

Do not copy library source code into this directory. Changes to `core` or `corebusiness` belong in `commercecommons`.
