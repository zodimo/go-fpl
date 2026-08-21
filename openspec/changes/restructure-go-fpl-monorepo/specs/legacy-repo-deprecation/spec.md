## ADDED Requirements

### Requirement: Legacy repositories remain resolvable
`github.com/zodimo/go-either` and `github.com/zodimo/go-maybe` SHALL remain live so existing consumers continue to resolve pinned versions.

#### Scenario: Existing pins keep resolving
- **WHEN** a consumer references `github.com/zodimo/go-either v0.3.3` or `github.com/zodimo/go-maybe v0.2.1`
- **THEN** those versions MUST remain fetchable from the legacy repositories

### Requirement: Legacy deprecation notice
Each legacy repository SHALL carry a README stating it is unmaintained and pointing to the `go-fpl` replacement.

#### Scenario: go-either deprecation
- **WHEN** the `github.com/zodimo/go-either` README is read
- **THEN** it MUST state the repository is unmaintained
- **AND** it MUST direct users to `github.com/zodimo/go-fpl/either`

#### Scenario: go-maybe deprecation
- **WHEN** the `github.com/zodimo/go-maybe` README is read
- **THEN** it MUST state the repository is unmaintained
- **AND** it MUST direct users to `github.com/zodimo/go-fpl/maybe`

### Requirement: No active development in legacy repos
Active development SHALL occur only in the `go-fpl` monorepo; the legacy repositories SHALL NOT receive feature changes.

#### Scenario: Legacy repos are frozen
- **WHEN** a new feature is added to `either` or `maybe`
- **THEN** it MUST be added under the `go-fpl/either` or `go-fpl/maybe` module path
- **AND** the legacy repositories MUST NOT be updated with that feature
