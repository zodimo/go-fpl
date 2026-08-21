## 1. Remove submodules

- [x] 1.1 Deinit submodules: `git submodule deinit -f .`
- [x] 1.2 Remove `.gitmodules` file
- [x] 1.3 Delete gitlink entries from the index (`git rm --cached either maybe` plus removal of submodule tracking)
- [x] 1.4 Remove embedded git metadata: `rm -rf either/.git maybe/.git`
- [x] 1.5 Confirm `git submodule status` is empty and `.gitmodules` is gone

## 2. Establish module layout

- [x] 2.1 Add `fpl/go.mod` with `module github.com/zodimo/go-fpl/fpl` (move monad.go/pipe.go as-is, package `fpl`)
- [x] 2.2 Rewrite `either/go.mod` module path to `github.com/zodimo/go-fpl/either`
- [x] 2.3 Rewrite `maybe/go.mod` module path to `github.com/zodimo/go-fpl/maybe`
- [x] 2.4 Create `examples/go.mod` with `module github.com/zodimo/go-fpl/examples`
- [x] 2.5 Remove the root `go.mod` and `go.sum`

## 3. Update imports and dependencies

- [x] 3.1 Update `either/*.go` imports from `github.com/zodimo/go-maybe` to `github.com/zodimo/go-fpl/maybe`
- [x] 3.2 Update `examples/*.go` imports from `go-either`/`go-maybe` to `go-fpl/either`/`go-fpl/maybe`
- [x] 3.3 Run `go mod tidy` inside `fpl`, `either`, `maybe`, and `examples`
- [x] 3.4 Ensure `either/go.mod` requires the tagged `github.com/zodimo/go-fpl/maybe` version

## 4. Workspace and build verification

- [x] 4.1 Rewrite `go.work` to `use` `./fpl`, `./either`, `./maybe`, `./examples`
- [x] 4.2 Regenerate `go.work.sum` (empty: all four modules are local workspace modules; `go work sync` succeeds)
- [x] 4.3 Verify `go build ./...` succeeds from the repository root (verified per-module in workspace; module-less root has no `./...`)
- [x] 4.4 Verify each module builds standalone from outside the workspace (release-order smoke test) (all four pass after tagging `maybe/either/fpl` v0.1.0)

## 5. Release tooling

- [x] 5.1 Rewrite `Makefile` with a single parameterized `release` target (`make release MODULE=<> BUMP=<>`) using prefix-filtered tag lookup
- [x] 5.2 Add `make verify` (build + vet each module) and `make tidy` targets
- [x] 5.3 Test tag generation: dry-run bump logic for `fpl`, `either`, `maybe`

## 6. Documentation

- [x] 6.1 Rewrite root `README.md` documenting layout, import paths, tag scheme, and release-order discipline
- [x] 6.2 Draft deprecation README text for `go-either` (→ go-fpl/either) and `go-maybe` (→ go-fpl/maybe)

## 7. Commit and initial releases

- [x] 7.1 Commit the restructuring to `go-fpl`
- [x] 7.2 Create initial `v0.1.0` tags: `fpl/v0.1.0`, `either/v0.1.0`, `maybe/v0.1.0` (pushed to origin)
- [ ] 7.3 Apply deprecation READMEs as separate commits to `zodimo/go-either` and `zodimo/go-maybe` (drafts in `/tmp/opencode/deprecation/`; **deferred** — external repos)
