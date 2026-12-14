# sorbet-result

Ruby gem adding `Typed::Result` (`Typed::Success` / `Typed::Failure`) to `sorbet-runtime`.

## Tooling

- Managed with `mise` (`mise.toml`)
- Run commands via `mise x -- bundle exec <cmd>`

## Testing & Quality

```sh
mise x -- bundle exec rake standard   # Lint / formatting (StandardRB)
mise x -- bundle exec rake sorbet     # Sorbet type checking (srb tc)
mise x -- bundle exec rake test       # Minitest suite
mise x -- bundle exec rake compiler   # Type checker failure/success tests
mise x -- bin/tapioca gem --verify    # Verify generated RBIs
```

## Conventions

- Sorbet typed (`# typed: strict` / `true`)
- StandardRB formatting
- Conventional commits (lowercase, imperative)
