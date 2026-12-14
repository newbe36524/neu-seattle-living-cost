# AGENTS.md

Astro static site showing Seattle cost of living for NEU students. It is a child repository of `newbe-mono`. Read [README.md](README.md) first.

## Layout

- `src/data/categories.yaml`: cost items (ids, categories, periods). Holds no person data.
- `src/data/profiles/*.yaml`: one file per contributor; amounts reference item ids. `author-downtown.yaml` is the template.
- `src/data/costs.ts`, `charts.ts`, `ledger.ts`: types, loading and build-time validation.
- `src/locales/<language>/{common,pages,data,ledger,charts}.yml`: all site copy. `zh-CN` is the baseline (`hagi18n.yaml`).
- `src/i18n/index.ts` and `astro.config.mjs`: the language lists. Keep both in step.
- `src/pages/`, `src/components/`, `src/layouts/`, `src/scripts/`, `src/styles/`: pages, UI and client scripts.
- `scripts/gen-issue-template.mjs`: generates `.github/ISSUE_TEMPLATE/submit-data.yml`.
- `.github/workflows/deploy.yml`: CI. Deploys to GitHub Pages on push to `main`.
- `.gitea/workflows/sync-main.yml`: NAS job that keeps GitHub's `main` following the NAS `main` (fast-forward only).
- `DESIGN.md`, `PRODUCT.md`, `.impeccable/design.json`: design notes.

## Commands

CI uses Node 24 and pnpm 12 with `pnpm install --frozen-lockfile`.

```bash
pnpm install
pnpm run dev              # http://localhost:4321/neu-seattle-living-cost/
pnpm run build            # astro check, then astro build into dist/
pnpm run i18n:check       # copy audit; CI runs it before the build
pnpm run i18n:sync        # dry run of baseline-to-other-language key sync; add -- --write to apply
pnpm run issue-template   # regenerate the submission form; -- --check in CI
pnpm run build:nd         # build with SITE_BASE=/ for the root-path host
```

## Conventions and traps

- Do not hand-edit `.github/ISSUE_TEMPLATE/submit-data.yml`. After adding, renaming or removing a cost item, run `pnpm run issue-template` and commit the result, or CI fails.
- Write new copy in `zh-CN` first, then sync the other languages. Values that are intentionally identical to the baseline are listed in `auditIdenticalAllowlist` in `hagi18n.yaml`.
- Names, descriptions and notes live in each language's `data.yml`, not in the YAML data files. Amounts are always shown in US dollars.
- Use `basis: estimate` only for numbers derived from reference prices. Estimates must not be mixed into reported totals.
- Commute time is never part of a dollar total.
- A new housing type touches several places at once: `HOUSING_TYPES` in `src/data/costs.ts`, the icon in `Glyph.astro`, the copy in every language's `common.yml`, and the options in `scripts/gen-issue-template.mjs`.
- The site is public. Do not add real names, emails, exact addresses or lease text to data or issues.
- Keep the redirect and routing settings in `astro.config.mjs`. The root path `/` is the HagiLight transit page and must not get an automatic redirect.
- `node_modules/`, `dist/` and `.astro/` are git-ignored build output.

## Git workflow

- Workflow form: `local-hub-source` (see the `hagi:repo-workflow` skill). `origin` is the NAS hub, `github` is the public host.
- Commit on `main`, then `git push origin main`. The hub relays it to GitHub.
- Never push to the `github` remote directly, and never force-push.
