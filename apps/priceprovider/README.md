# Pricemanager App

This is an Angular application that provides a user interface for the Price Provider service.

For detailed information on the project's architecture, development guidelines, and conventions, please see the [AGENTS.md](AGENTS.md) file.

This project was generated using [Angular CLI](https://github.com/angular/angular-cli) version 22.3.2 and is verified with TypeScript 6.0.3 on Node.js 26 LTS (see `.nvmrc`).

## Developer Setup

### Prerequisites

#### Node.js and npm

Node.js and npm are required to build and run this application. The recommended way to install and manage Node.js versions is via **NVM (Node Version Manager)**:

*   **NVM** (optional but recommended): [https://github.com/nvm-sh/nvm](https://github.com/nvm-sh/nvm)

    Install the Node.js version specified in `.nvmrc` (if present) or the latest LTS release:
    ```bash
    nvm install --lts
    nvm use --lts
    ```

    If you prefer not to use NVM, download and install Node.js (which includes npm) directly from [https://nodejs.org/](https://nodejs.org/).

#### Angular CLI

Once Node.js and npm are installed, install the Angular CLI globally:

```bash
npm install -g @angular/cli
```

Verify the installation:

```bash
ng version
```

## Build order for app + shared libraries

The shared base libraries (`core`, `corebusiness`) live in the sibling [`commercecommons`](https://github.com/commerce-stack-solutions/commercecommons) repository (`../../../commercecommons/apps-libs`).

Build the shared libraries first, then build this app:

```bash
cd ../../../commercecommons/apps-libs
npm ci
npm run build

cd ../../priceprovider/apps/priceprovider
npm ci
npm run build
```

`corebusiness` depends on `core` (handled by `npm run build` in `commercecommons/apps-libs`). Rebuild `commercecommons/apps-libs` whenever shared library code changes.

## Development server

To start a local development server, run:

```bash
ng serve
```

Once the server is running, open your browser and navigate to `http://localhost:4200/`. The application will automatically reload whenever you modify any of the source files.

## Code scaffolding

Angular CLI includes powerful code scaffolding tools. To generate a new component, run:

```bash
ng generate component component-name
```

For a complete list of available schematics (such as `components`, `directives`, or `pipes`), run:

```bash
ng generate --help
```

## Building

To build the project run:

```bash
ng build
```

This will compile your project and store the build artifacts in the `dist/` directory. By default, the production build optimizes your application for performance and speed.

## Running unit tests

To execute unit tests with the [Karma](https://karma-runner.github.io) test runner, use the following command:

```bash
ng test
```

## Running end-to-end tests

For end-to-end (e2e) testing, run:

```bash
ng e2e
```

Angular CLI does not come with an end-to-end testing framework by default. You can choose one that suits your needs.

## Additional Resources

For more information on using the Angular CLI, including detailed command references, visit the [Angular CLI Overview and Command Reference](https://angular.dev/tools/cli) page.
