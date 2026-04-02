# CLAUDE.md

## Project Overview

This is the source repository for **docs.github.com** — GitHub's official documentation site. It's a Next.js application with Express middleware, serving Markdown content with Liquid templating, versioned across GitHub products (Free/Pro/Team, Enterprise Server, GitHub AE, Enterprise Cloud).

## Tech Stack

- **Framework:** Next.js 11 + Express.js
- **Language:** Mixed JavaScript (utilities/middleware/tests) and TypeScript (React components/pages)
- **UI:** React 17, Primer design system (@primer/react, @primer/css), styled-components
- **Content:** Markdown with YAML frontmatter, Liquid templating (liquidjs)
- **Markdown pipeline:** unified/remark/rehype
- **Search:** Lunr.js (client-side)
- **Node version:** >=16.x

## Directory Structure

```
content/          # Markdown documentation files with YAML frontmatter
data/             # Reusable YAML/JSON data (variables, reusables, features)
pages/            # Next.js page routes (TypeScript/React)
components/       # React components (TypeScript .tsx)
lib/              # JavaScript utilities and business logic
middleware/       # Express middleware (routing, redirects, i18n, caching)
stylesheets/      # SCSS stylesheets
tests/            # Jest test suite
script/           # Development and CI utility scripts
translations/     # Internationalized content (cn, ja, es, pt)
includes/         # Includable content snippets
assets/           # Static assets (images, fonts)
contributing/     # Contributor documentation
```

## Development Commands

```bash
npm ci                  # Install dependencies (use ci, not install)
npm start               # Dev server on port 4000 (English + Japanese only)
npm run start-all-languages  # Dev server with all languages
npm run build           # Next.js production build
npm test                # Run full Jest test suite
npm run lint            # ESLint across JS/TS/MJS/TSX files
npm run prettier-check  # Check formatting
npm run prettier        # Auto-fix formatting
npm run tsc             # TypeScript type checking (no emit)
npm run browser-test    # Puppeteer browser tests
```

## Code Style & Conventions

### Formatting (Prettier)
- No semicolons
- Single quotes
- 100 character line width
- Arrow parens: always
- YAML files: single quotes

### Linting (ESLint)
- Extends: `eslint:recommended`, `standard`, `prettier`
- TypeScript files: `@typescript-eslint` parser with `jsx-a11y` accessibility rules
- No extraneous dependencies enforced
- Pre-commit: lint-staged runs ESLint + Prettier on staged files (via Husky)

### TypeScript
- Strict mode enabled
- React components and pages: `.tsx` / `.ts`
- Utilities, middleware, tests: `.js` / `.mjs`
- `npm run tsc` must pass with no errors

### Naming Conventions
- React components: PascalCase (e.g., `DefaultLayout.tsx`)
- Utilities/middleware: kebab-case (e.g., `detect-language.js`, `cache-control.js`)
- Test files: located in `tests/` matching source structure

## Testing

- **Framework:** Jest 27 with node test environment
- **Coverage thresholds:** 95% branches, 95% functions, 95% lines
- **Server auto-management:** Tests auto-start/stop a server via `globalSetup`/`globalTeardown`
- **Browser tests:** Puppeteer via `jest-puppeteer` preset (run with `BROWSER=1`)
- **Test location:** `tests/` directory, matched by `**/tests/**/*.js`
- **Key env vars:**
  - `BROWSER=1` — run browser tests
  - `TEST_TRANSLATION=true` — run translation linting

## Content Authoring

### Markdown Files
- Located in `content/` organized by product area
- YAML frontmatter required (title, intro, versions, etc.)
- Use Liquid templating for conditional/versioned content
- Reusable text snippets via `data/reusables/`
- Feature flags via `data/features/` YAML files

### Versioning
Content is versioned for multiple GitHub products. Frontmatter `versions` field controls which product versions a page appears in.

### Internationalization
- Primary language: English (`content/`)
- Translations: `translations/` directory (Chinese, Japanese, Spanish, Portuguese)
- Translation managed via Crowdin

## CI/CD

- **CI:** GitHub Actions
- **Key workflows:**
  - `code-lint.yml` — ESLint
  - `browser-test.yml` — Puppeteer tests
  - `azure-prod-build-deploy.yml` — Production deployment
- **Deployment:** Docker multi-stage build to Azure
- **Pre-commit hooks:** Husky + lint-staged (ESLint fix + Prettier)

## Before Submitting Changes

1. `npm run lint` — no lint errors
2. `npm run tsc` — no type errors
3. `npm test` — all tests pass
4. `npm run prettier-check` — formatting is correct
