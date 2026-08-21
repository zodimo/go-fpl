## ADDED Requirements

### Requirement: Per-module version tags
Each publishable module SHALL be versioned with a git tag prefixed by its module directory path.

#### Scenario: fpl version tags
- **WHEN** a version of the `fpl` module is released
- **THEN** the tag MUST match the pattern `fpl/vX.Y.Z`

#### Scenario: either version tags
- **WHEN** a version of the `either` module is released
- **THEN** the tag MUST match the pattern `either/vX.Y.Z`

#### Scenario: maybe version tags
- **WHEN** a version of the `maybe` module is released
- **THEN** the tag MUST match the pattern `maybe/vX.Y.Z`

### Requirement: Module-local tag lookup
The release tooling SHALL derive the current version of a module only from tags bearing that module's prefix.

#### Scenario: Sibling tags are ignored
- **WHEN** computing the current version of `fpl`
- **THEN** tags such as `either/v0.4.0` MUST NOT be treated as the `fpl` version

### Requirement: Parameterized release target
The Makefile SHALL provide a single `release` target parameterized by module and bump level.

#### Scenario: Usage requires module and bump
- **WHEN** `make release` is invoked without `MODULE` or `BUMP`
- **THEN** it MUST print usage and exit with a non-zero status

#### Scenario: Patch bump
- **WHEN** `make release MODULE=either BUMP=patch` is run and the latest `either` tag is `either/v0.4.0`
- **THEN** it MUST create tag `either/v0.4.1`

#### Scenario: Minor bump
- **WHEN** `make release MODULE=maybe BUMP=minor` is run and the latest `maybe` tag is `maybe/v0.2.1`
- **THEN** it MUST create tag `maybe/v0.3.0`

#### Scenario: Major bump
- **WHEN** `make release MODULE=fpl BUMP=major` is run and the latest `fpl` tag is `fpl/v0.1.0`
- **THEN** it MUST create tag `fpl/v1.0.0`

### Requirement: Dependency release order
When a module that depends on a sibling module is released, the dependency SHALL be tagged and pinned before the dependent module is tagged.

#### Scenario: either depends on maybe
- **WHEN** `either` is being released and its `go.mod` requires `github.com/zodimo/go-fpl/maybe`
- **THEN** a `maybe/v*` tag for the required version MUST exist before the `either/v*` tag is created
- **AND** `either/go.mod` MUST `require` that tagged version

### Requirement: Offline verification target
The Makefile SHALL provide a `verify` target that builds and vets every module.

#### Scenario: verify runs build and vet per module
- **WHEN** `make verify` is run
- **THEN** `go build` and `go vet` MUST run inside each of `fpl`, `either`, `maybe`, and `examples`
- **AND** the target MUST fail if any module fails to build or vet
