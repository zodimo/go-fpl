# Proposal: Restructure go-fpl as a multi-module monorepo

## Why

`go-fpl` currently vendors `go-either` and `go-maybe` as git submodules, which forces a clunky two-step commit/push workflow and splits the source of truth across three repositories. We want a single monorepo that owns all three libraries with clean import paths and independent release cycles per module.

## What Changes

- **Remove git submodules.** `either/` and `maybe/` stop being gitlinks and become normal directories with their own `go.mod`.
- **Introduce four nested modules** under `go-fpl`:
  - `github.com/zodimo/go-fpl/fpl` — the existing FP combinators (moved to `fpl/`)
  - `github.com/zodimo/go-fpl/either` — `either/`
  - `github.com/zodimo/go-fpl/maybe` — `maybe/`
  - `github.com/zodimo/go-fpl/examples` — `examples/` (never tagged/published)
- **Drop the root `go.mod`.** The repo root becomes a module-less workspace container holding only `go.work` and `go.work.sum`.
- **Rewrite `go.work`** to `use` all four modules so internal imports resolve locally.
- **Update imports** in `either/` and `examples/` from the old `github.com/zodimo/go-either` / `go-maybe` paths to the new `go-fpl/...` paths.
- **Per-module semantic versioning** via path-prefixed git tags (`fpl/vX.Y.Z`, `either/vX.Y.Z`, `maybe/vX.Y.Z`), managed by Makefile helpers.
- **Frozen legacy repositories.** `zodimo/go-either` and `zodimo/go-maybe` stay live but unmaintained, with READMEs pointing users to the `go-fpl` equivalents. Existing pins keep resolving.

## Capabilities

### New Capabilities
- `module-layout`: The repository layout as a Go workspace with four nested modules, new import paths, and a module-less root.
- `release-versioning`: Per-module semver tagging scheme, tag filtering, and the dependency release-order discipline.
- `legacy-repo-deprecation`: Freezing `zodimo/go-either` and `zodimo/go-maybe` as unmaintained stubs with deprecation READMEs.

### Modified Capabilities
<!-- None. This is the first OpenSpec change for this repo. -->

## Impact

- **Code moved**: `fpl/monad.go`, `fpl/pipe.go`, `either/*`, `maybe/*`, `examples/*`.
- **Import path changes (BREAKING for existing consumers of submodules)**: `github.com/zodimo/go-either` → `github.com/zodimo/go-fpl/either`; `github.com/zodimo/go-maybe` → `github.com/zodimo/go-fpl/maybe`.
- **Config files rewritten**: `.gitmodules` (removed), `go.mod`/`go.sum` (root, removed), `go.work`/`go.work.sum` (rewritten), `Makefile` (reworked for per-module tags).
- **External repos touched**: `github.com/zodimo/go-either`, `github.com/zodimo/go-maybe` READMEs (separate commits, outside this repo).
- **No change** to `fpl` package API (`Monad`, `Pipe`); internal behavior of either/maybe is preserved from v0.3.3 / v0.2.1.
