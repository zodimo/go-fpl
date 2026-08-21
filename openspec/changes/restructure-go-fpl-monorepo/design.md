# Design: Restructure go-fpl as a multi-module monorepo

## Context

Today `go-fpl` is a single module (`github.com/zodimo/go-fpl`) that vendors `go-either` and `go-maybe` as git submodules (gitlinks pointing to `github.com/zodimo/go-either` and `github.com/zodimo/go-maybe`). A root `go.work` links the submodules so the `fpl` code and `examples` can import them locally. The repo has no commits yet (staged initial files).

The goal is a single source-of-truth monorepo with clean `go-fpl/*` import paths and independent release cycles per module, while keeping the old `zodimo/go-either` and `zodimo/go-maybe` repositories live-but-frozen so existing consumers keep resolving.

Constraint that shapes everything: for modules on `github.com`, the import path **is** the git URL and cannot be natively redirected to a subdirectory of another repo. Therefore we keep the old repos as frozen stubs rather than trying to redirect.

## Goals / Non-Goals

**Goals:**
- One monorepo owning `fpl`, `either`, `maybe` as independent Go modules with their own `go.mod` and version cycle.
- Clean new import paths: `github.com/zodimo/go-fpl/fpl`, `/either`, `/maybe`.
- Local development resolution via `go.work` (no network fetches between internal modules).
- Per-module semver via path-prefixed git tags, managed by Makefile helpers.
- Existing consumers of `zodimo/go-either`/`go-maybe` continue to work unchanged.

**Non-Goals:**
- Physical mirroring or CI subtree push to keep old repos in sync (they are frozen, not mirrored).
- Release automation (Release Please / Renovate / GoReleaser) — manual tags + Makefile only.
- Changing the `fpl` package API (`Monad`, `Pipe`) or either/maybe behavior.

## Decisions

### D1. Root is module-less; all components are nested modules
The repo root keeps no `go.mod`. `go.work` at root `use`s `./fpl`, `./either`, `./maybe`, `./examples`. Each of those is its own module. `examples` is a module too (so `go.work` can resolve its imports) but is never tagged or published.

Rationale: a root umbrella `go.mod` would add a confusing fifth module with nothing meaningful to publish. A module-less root is the standard multi-module repo pattern.
Alternative considered: keep root as the `fpl` module (repo-name-as-module-path). Rejected — user explicitly wants `fpl` as a nested module with its own tag prefix.

### D2. `fpl` is a nested module, not the root
`github.com/zodimo/go-fpl/fpl` with `fpl/go.mod`, tagged `fpl/vX.Y.Z`. Its package stays `fpl` (unchanged API).

### D3. Path-prefixed tags for independent release cycles
Go resolves nested modules by directory path, so tags are prefixed by the module directory:
- `fpl/vX.Y.Z`, `either/vX.Y.Z`, `maybe/vX.Y.Z`.
- `examples/` is never tagged.
- Since these are fresh module paths, versioning starts at `v0.1.0` for each (the frozen legacy repos retain v0.3.3 / v0.2.1 history).

### D4. One parameterized Makefile release target
`make release MODULE=<fpl|either|maybe> BUMP=<patch|minor|major>` computes the next tag from `git tag -l '<MODULE>/v*'` (filtered by prefix to avoid picking up sibling-module tags) and tags it. Plus `make verify` and `make tidy` quality-gate targets.
Alternative considered: per-module targets (`tag-either-patch`, etc.) — rejected as repetitive; parameterized is DRYer.
The existing Makefile's `git tag -l | sort -V | tail -n1` bug (misreading sibling tags as "latest") is fixed by prefix filtering.

### D5. Release-order discipline for inter-module consistency
`go.work` hides dependency mismatches locally (it always uses local code), but external consumers ignore `go.work`. When `either` (which requires `maybe`) is released, `maybe` must be tagged **first**, and `either/go.mod`'s `require` pinned to the tagged version. `make verify` runs `go build` inside each module as a local smoke test.

### D6. Frozen legacy repos
`zodimo/go-either` (v0.3.3) and `zodimo/go-maybe` (v0.2.1) are left live and unmaintained. Each gets a deprecation README pointing to the `go-fpl` equivalent. No code changes; existing pins keep resolving.

## Risks / Trade-offs

- **Local/external version drift** → Mitigate with D5 release order + `make verify` (build each module outside the workspace context).
- **Existing submodule consumers break** if they relied on the submodule layout → The submodule setup was unpublished and pre-first-commit; the only external surface is the frozen legacy repos, which are untouched. New import paths are a fresh, documented starting point.
- **Repo name `go-fpl` no longer matches the library import path** (`go-fpl/fpl`) → Minor cosmetic oddity; README documents the layout. Acceptable trade-off for an independent `fpl` release cycle.
- **Tag-filtering mistakes in Makefile** → `git tag -l '<MODULE>/v*'` restricts to that module's prefix only.
- **`examples` accidentally published** → It is never tagged, so it cannot be fetched via `go get`; document it as non-publishable.

## Migration Plan

1. Drop submodules: `git submodule deinit -f .`, delete `.gitmodules`, `rm -rf either/.git maybe/.git`, remove the gitlinks from the index.
2. Add `fpl/go.mod`, `examples/go.mod`; rewrite `either/go.mod` and `maybe/go.mod` module paths to `go-fpl/...`.
3. Update internal imports in `either/*.go` and `examples/*.go` to the new `go-fpl/*` paths; `go mod tidy` each module.
4. Rewrite `go.work` (and regenerate `go.work.sum`) to `use` all four modules.
5. Rewrite `Makefile` with the parameterized `release`, `verify`, `tidy` targets.
6. Rewrite root `README.md` documenting the layout, import paths, tag scheme, and release order.
7. Commit the restructuring to `go-fpl`; create initial `v0.1.0` tags for `fpl`, `either`, `maybe`.
8. Separately commit deprecation READMEs to `zodimo/go-either` and `zodimo/go-maybe`.

**Rollback:** Since the repo has no commits yet, the staged files are the only "before" state. If migration fails, the submodule files and root `go.mod`/`go.work` can be restored from the initial staged snapshot.

## Open Questions

- Initial version numbers: confirmed starting at `v0.1.0` for each new module path.
- Whether `examples` should eventually become `*_test` example functions inside each module rather than a standalone module (future cleanup, out of scope).
