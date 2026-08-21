# go-fpl

Functional programming helpers for Go: `Maybe`, `Either`, and a small `Pipe` /
`Monad` toolkit.

This repository is a **multi-module Go workspace**. Each library lives in its
own nested module with an independent release cycle, and the repo root is
module-less (it holds only `go.work` / `go.work.sum`).

## Layout

| Path          | Module path                           | Package   | Published |
|---------------|---------------------------------------|-----------|-----------|
| `fpl/`        | `github.com/zodimo/go-fpl/fpl`        | `fpl`     | yes       |
| `either/`     | `github.com/zodimo/go-fpl/either`     | `either`  | yes       |
| `maybe/`      | `github.com/zodimo/go-fpl/maybe`      | `maybe`   | yes       |
| `examples/`   | `github.com/zodimo/go-fpl/examples`   | `main`    | **no**    |

## Import paths

All libraries are imported from the `go-fpl` monorepo:

```go
import (
    "github.com/zodimo/go-fpl/either"
    "github.com/zodimo/go-fpl/fpl"
    "github.com/zodimo/go-fpl/maybe"
)
```

These are the **new** canonical import paths. The legacy
`github.com/zodimo/go-either` and `github.com/zodimo/go-maybe` repositories are
frozen (unmaintained) and redirect users here.

## Tag scheme

Each publishable module is versioned independently with a git tag prefixed by
its module directory:

- `fpl/v0.1.0`, `fpl/v1.2.3`, ...
- `either/v0.1.0`, ...
- `maybe/v0.1.0`, ...

`examples/` is never tagged or published.

## Development

The root `go.work` wires the four modules together so local imports resolve
without network fetches.

```sh
make verify   # go build + go vet in every module
make tidy     # go mod tidy in every module
make test     # go test ./... in every module
```

## Releasing a module

```sh
make release MODULE=maybe BUMP=patch    # maybe/v0.1.0 -> maybe/v0.1.1
make release MODULE=either BUMP=minor   # either/v0.1.0 -> either/v0.2.0
make release MODULE=fpl BUMP=major      # fpl/v0.1.0 -> fpl/v1.0.0
```

Add `DRY_RUN=1` to preview the tag without creating it.

### Release-order discipline

`either` depends on `maybe`. External consumers ignore `go.work`, so when a
module depends on a sibling, the **dependency must be tagged and pinned first**:

1. Release `maybe` first (its `v*` tag must exist).
2. Ensure `either/go.mod` `require`s the pinned `github.com/zodimo/go-fpl/maybe vX.Y.Z`.
3. Then release `either`.

`make verify` builds each module in isolation as a smoke test for this ordering.
