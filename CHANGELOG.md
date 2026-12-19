# Changelog
All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [2.0.0] - 2026-12-19

### Added

- Add `Typed::Result#map` and `Typed::Result#map_err` to transform the payload of a `Typed::Success` or the error of a `Typed::Failure` with a block that returns a plain value. Sorbet tracks the new payload or error type, so `map_err` can turn the mixed errors of an `and_then` chain into one error type (#81).

### Changed

- **BREAKING** `Success` and `Failure` are covariant; widening their type arguments is supported, and narrowing an unknown object to either variant yields `T.anything` rather than `T.untyped`.
- **BREAKING** `NoPayloadOnFailureError#failure` now holds `Failure[T.anything]`; callers must narrow its error before using it.
- **BREAKING** `Success#and_then` always rejects a non-Result block value with a `TypeError` recommending `#map`, even when signature checks are disabled. Code that returned plain values from `and_then` blocks now raises; use `#map` for them.
- The README demonstrates Sorbet narrowing with `is_a?`, exhaustive `case` handling, and a `T::Enum` error recipe.
- Public library APIs have documentation comments for editor hovers and generated RBIs.
- Minitest assertions have Sorbet signatures, and their comparison helper no longer leaks into test classes.
- **BREAKING** `Typed::Success` and `Typed::Failure` now define `eql?` and `hash`, so equal results work with `uniq`, `Hash` keys and `Set`. `==` is unchanged, while `eql?` follows Ruby's key equality, so `Success.new(1)` and `Success.new(1.0)` are `==` but remain separate keys. A `Success` and a `Failure` holding the same value are never equal or `eql?`. Code that relied on results being distinct `Hash` keys or `Set` members when equal must now expect them to collapse.
- **BREAKING** `Typed::Success` and `Typed::Failure` instances are now frozen when created and raise `FrozenError` if modified, for example by `instance_variable_set`. Freezing is shallow: mutating a payload or error that is an array, string or hash after using a result as a `Hash` key or `Set` member can still break that lookup.
- **BREAKING** Every signature in `lib/` is now `.checked(:tests)`, so Sorbet verifies them at runtime only after `T::Configuration.enable_checking_for_sigs_marked_checked_tests` is called, and signature checks do not raise `TypeError` unless enabled. The separate `and_then` Result guard remains active. Call it at boot, before any signature runs: Sorbet rejects enabling it later. A three-step `and_then` chain measured about 3x faster under YJIT.
- Package only `lib/**/*.rb`, `README.md`, `CHANGELOG.md` and `LICENSE.txt` in the gem (about 12 KB instead of 1 MB), drop `bindir` and `executables`, and name `Typed::Result` in the gemspec summary. CI now also forbids `sorbet/`, `Gemfile*`, `mise.toml` and `GEMINI.md` in the package.
- `assert_payload`, `assert_error`, `refute_payload` and `refute_error` first assert the variant, so a wrong variant fails the test instead of raising `NoPayloadOnFailureError` or `NoErrorOnSuccessError`. Every Minitest assertion now accepts an optional `msg`.
- Add `Typed::NoPayloadOnFailureError#failure`, and chain the original exception as its `cause` when a `Typed::Failure` holds an `Exception`. Correct the doc comment of `Typed::NoErrorOnSuccessError`.
- Shorten the return type of the abstract `Typed::Result#and_then` to `Result[T.type_parameter(:U), T.any(T.type_parameter(:T), Error)]`; there is no runtime change.
- Fix README typos and `blob/master` links.
- Normalize `./lib/typed/*.rb` line numbers in `test/test_type_checker.sh` snapshots.
- **BREAKING** Require Ruby `>= 4.0` and `sorbet-runtime` `~> 0.6` in `sorbet-result.gemspec`, and target Ruby `4.0` in `.standard.yml`.
- Upgrade development Ruby to `4.0.10`, Bundler to `4.1.2`, `sorbet` to `0.6.13766`, and `tapioca` to `0.20.0` (with `rubydex` `0.4.4`, `parallel` `2.3.0`, and `rexml` `3.4.8`, removing `yard` and `yard-sorbet`), regenerate gem RBIs and Sorbet 0.6 compiler snapshots, and ignore build-specific Sorbet RBI links in `test/test_type_checker.sh`.
- Upgrade development `sorbet`, `sorbet-runtime`, `sorbet-static`, and `sorbet-static-and-runtime` to `0.6.13796`, `debug` to `1.12.0`, and `json` to `3.3.1`.
- Type `Typed::Success#==` and `Typed::Failure#==` parameters as `T.anything` with `case` narrowing for Sorbet 0.6 compatibility.
- Update CI to run the `Ruby 4.0.10 Tooling` gate and test the packaged gem on Ruby `4.0` against both latest `sorbet-runtime` and the `0.6.12449` lower bound.

## [1.5.0] - 2026-12-14

### Changed

- Pin development Ruby to `3.4.13` in `.ruby-version` and `mise.toml` while retaining consumer compatibility with Ruby `>= 3.2` and `sorbet-runtime` `~> 0.5.0`.
- Refresh `spoom` (`1.8.14`), `rbi` (`0.5.0`), and `rbs` (`4.3.0`) while keeping `sorbet` `0.5.12443` and `tapioca` `0.17.9`, and regenerate gem RBIs.
- Split CI into a Ruby `3.4.13` tooling and RBI quality gate and an isolated packaged-gem test matrix across Ruby `3.2`, `3.3`, and `3.4`.

## [1.4.1] - 2026-12-14

### Changed

- Constrain `sorbet-runtime` dependency to `~> 0.5.0` to stay on Sorbet 0.5.x for Ruby 3.2.
- Update Ruby version to 3.2.11, add `mise.toml` tooling configuration, update development dependencies (including `sorbet` 0.5.12443, `rexml` 3.4.7, `standard` 1.57.0, `minitest` 6.1.0, and `tapioca` `< 0.17.10`), and regenerate gem RBIs.

## [1.4.0] - 2025-06-29

### Removed

- **POTENTIALLY BREAKING** Remove support for Ruby < 3.2.

## [1.3.0] - 2025-06-29

### Added

- Added error details to `Typed::NoPayloadOnFailureError` error message

## [1.2.0] - 2024-11-03

### Added

- Add `Typed::Success(payload)` and `Typed::Failure(error)` convenience method (no more `.new`-ing!)
- Add `Typed::Success#==` and `Typed::Failure#==` implementations

### Removed

- **POTENTIALLY BREAKING** Remove support for Ruby < 3.1.

## [1.1.0] - 2024-02-21

### Added

- Add minitest assertions for Results

### Changed

- Switched to Standard over using Rubocop directly

## [1.0.0] - 2023-06-20

### Removed

- Remove support for Ruby < 3.0

## [0.3.1] - 2023-06-20

### Added

- Add `#on_error` to `Typed::Result` to allow behavior when an error is encountered during chaining.
- Add `#payload_or` to `Typed::Result` to allow callers to specify a default value if `Failure` is returned.

## [0.3.0] - 2023-06-06

### Added

- Add `.blank` to create a `Typed::Success` with a `nil` payload or a `Typed::Failure` with a `nil` error.
- Add `#and_then` to `Typed::Result` to allow chaining of results. See #14 for more details.

### Changed

- *Breaking* Make `Typed::Success#Error` and `Typed::Failure#Payload` fixed to `T.noreturn`. This allows to specify the other type_member only when using generics. See #8 for more details
- *Breaking* Remove `T.nilable` from `Payload` and `Error` parameters in `Typed::Success.new` and `Typed::Failure.new`. Nilability will now need to be specified in the generic type. This also means that you'll need to use the new `.blank` instead of `.new` when you want to create a `Typed::Success` or `Typed::Failure` with a `nil` payload or error.
- *Breaking* Change `Typed::Success` and `Typed::Failure` initialize arguments from keyword to positional.
- Improve `Typed::Success.new` and `Typed::Failure.new` to make them generic methods and automatically infer the type of the `payload` and `error` arguments. See #8 for more details

## [0.2.1] - 2023-05-18

### Added

- Automated gem release process

### Changed

- Update dependencies

## [0.2.0] - 2023-04-21

### Changed

- *Breaking* Updated all `T::` modules to `Typed::`. This allows the Sorbet project freedom to explore these constants in the future.
- Pulled in Zeitwerk for autoloading.

## [0.1.1] - 2023-04-17

### Changed

- Updated `T::Result` to be an abstract class, instead of an interface module.

### Fixed

- `bin/console` now requires the correct file.

## [0.1.0] - 2023-04-17

### Added

- `T::Result`, `T::Success` and `T::Failure` types.
- Basic documentation.
