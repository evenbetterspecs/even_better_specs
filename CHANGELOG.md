# Changelog

All notable changes to this project are documented in this file.
The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.4.1.pre] - 2026-12-08

### Changed

- `RouteHelpers` message: when the route has no name (Rails names none whose path has a dynamic segment), it
  suggests giving it one with `as:`.

## [0.4.0.pre] - 2026-12-07

### Added

- `FactoryOverCreate` cop: records are built with factories, not with `Model.create!`, `Model.new(...).save` or
  `Model.find_or_create_by!` (the described class is skipped).
- `RepeatedAttributesToTrait` cop (info severity): a literal attribute passed to the same factory at least `Min` (3)
  times in a spec file should be a trait.

## [0.3.1] - 2026-12-07

### Fixed

- `even_better_specs --version` (and `-v`) prints the gem's version, with RuboCop's in brackets, instead of only RuboCop's.

## [0.3.0] - 2026-12-07

### Added

- `NoHelperMethods` cop: examples do not call methods defined in the spec file.
- `RouteHelpers` cop (info severity): request specs call route helpers instead of hardcoding path strings.

## [0.2.0]

### Added

- `--diff[=BASE]` option: report only offenses on lines changed since a git revision (default `HEAD`).

## [0.1.0] - 2026-10-30

### Added

- `even_better_specs` CLI that runs with its own config, so it works in projects without rubocop in their Gemfile.
- Cops for the Even Better Specs guidelines: `DescribeMethod`, `FactoriesNotFixtures`, `UseSubject`,
  `ShortDescription`, `GroupExpectations`, `AllPossibleCases` (info severity), `RequestSpecs`, `ExpectSyntax`,
  `RedundantRequire` (autocorrectable), `NoLet`, `NoHooks`, `NoSharedExamples`, `StubEnv`, `CreateOnlyNeededData`.
- rubocop-rspec cops enabled: `DescribeClass`, `ContextMethod`, `ContextWording`, `DescribedClass`, `VerifiedDoubles`.
