## ADDED Requirements

### Requirement: Multi-module repository layout
The `go-fpl` repository SHALL be organized as a Go workspace with a module-less root containing `go.work` and `go.work.sum`, and four nested modules: `fpl`, `either`, `maybe`, and `examples`.

#### Scenario: Workspace references all modules
- **WHEN** `go.work` is evaluated
- **THEN** it MUST `use` `./fpl`, `./either`, `./maybe`, and `./examples`

#### Scenario: No root module
- **WHEN** the repository root is inspected
- **THEN** there MUST NOT be a `go.mod` at the root

### Requirement: Nested module import paths
Each nested module SHALL declare its own `go.mod` with a `go-fpl` module path.

#### Scenario: Module paths are declared
- **WHEN** each module's `go.mod` is read
- **THEN** `fpl/go.mod` MUST declare `module github.com/zodimo/go-fpl/fpl`
- **AND** `either/go.mod` MUST declare `module github.com/zodimo/go-fpl/either`
- **AND** `maybe/go.mod` MUST declare `module github.com/zodimo/go-fpl/maybe`
- **AND** `examples/go.mod` MUST declare `module github.com/zodimo/go-fpl/examples`

### Requirement: Internal imports use go-fpl paths
Code within the repository SHALL import sibling modules via their `github.com/zodimo/go-fpl/...` paths.

#### Scenario: Either imports maybe
- **WHEN** `either` source files are checked
- **THEN** they MUST import `github.com/zodimo/go-fpl/maybe` (not `github.com/zodimo/go-maybe`)

#### Scenario: Examples import all libraries
- **WHEN** `examples` source files are checked
- **THEN** they MUST import `github.com/zodimo/go-fpl/either` and `github.com/zodimo/go-fpl/maybe`

### Requirement: Submodule removal
The repository SHALL NOT contain git submodule references for `either` or `maybe`.

#### Scenario: No gitlinks remain
- **WHEN** `.gitmodules` is checked
- **THEN** it MUST NOT exist (or contain no entries)
- **AND** `either/.git` and `maybe/.git` MUST NOT be gitlink files

### Requirement: Local builds resolve internally
Running `go build ./...` from the repository root SHALL succeed using only local module sources.

#### Scenario: Workspace build succeeds
- **WHEN** `go build ./...` is run from the repository root
- **THEN** it MUST exit successfully

### Requirement: Examples are non-publishable
The `examples` module SHALL never be versioned or published.

#### Scenario: Examples are not tagged
- **WHEN** release tags are inspected
- **THEN** there MUST NOT be any `examples/v*` tag
