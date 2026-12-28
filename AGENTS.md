# Ruby Next Development Guidelines

## Project overview

Ruby Next brings modern Ruby features to older Ruby versions and alternative implementations through polyfills and a transpiler.

### Architecture

- `RubyNext::Core` provides polyfills (`lib/ruby-next/core/`) through refinements (`using RubyNext`) or global core extensions.
- `RubyNext::Language` applies feature-specific rewriters (`lib/ruby-next/language/rewriters/`). Text rewriters run before parsing.
- The default `rewrite` mode edits selected ranges of source text. The `ast` mode transforms the syntax tree and regenerates source with Unparser.
- `ruby-next/language/runtime` uses require hooks to transpile files as Ruby loads them.
- The CLI (`lib/ruby-next/commands/`) transpiles files ahead of time with `nextify` and generates standalone core extensions with `core_ext`.

### Dependencies and compatibility

- Keep `ruby-next-core` free of runtime dependencies. Declare transpiler runtime dependencies in `ruby-next.gemspec` and development dependencies in `ruby-next-core.gemspec`.
- Prefer feature detection over Ruby version checks. Preserve native behavior when the running Ruby already supports a feature.
- Keep edge and proposed syntax behind their respective feature flags (`RUBY_NEXT_EDGE` and `RUBY_NEXT_PROPOSED`).
- Ruby Next transpiles its own source for older Rubies. Edit the source under `lib/` and run `make transpile` to regenerate `lib/.rbnext/`. Never edit generated files by hand.

### Adding new features

- For a polyfill, use `RubyNext::Core.patch` and specify the Ruby version that introduced the feature. Supply a `supported:` check when method presence alone is insufficient.
- Check how the patch works as both a refinement and a core extension. Use `core_ext: :prepend` when the implementation calls `super`.
- For new syntax, follow a similar rewriter and define `NAME`, `SYNTAX_PROBE`, and `MIN_SUPPORTED_VERSION`. Call `context.track!` when applying a transformation.
- Register stable rewriters in `lib/ruby-next/language.rb` and experimental ones in `rewriters/edge.rb` or `rewriters/proposed.rb`. Check the order when one rewriter produces syntax that another must transform.

## Testing guidelines

### Running specs

- Run the full suite with `make test`. The `bin/mspec` wrapper clones MSpec on first use.
- Run a single file with `bundle exec bin/mspec spec/language/it_param_spec.rb`. Select suites with `:language`, `:core`, `:integration`, or `:cli`.
- Run `make test-all` to also run language and core specs with the gem's core extensions (`CORE_EXT=gem`) and generated extensions (`CORE_EXT=generated`).
- Run `RUBY_NEXT_TRANSPILE_MODE=ast bundle exec bin/mspec :language` to test AST mode.
- MSpec enables edge and proposed syntax by default. Run `STABLE_RUBY=true bundle exec bin/mspec :language :integration :cli` to skip enabling proposed syntax.
- Run `make lint` for RuboCop.

### Writing specs

- Use MSpec and follow the conventions in nearby specs. Prefer testing observable Ruby behavior.
- Follow `DEVELOPMENT.md` when importing ruby/spec examples. Preserve the upstream structure and code, add a `# source:` link, and put `using RubyNext` before the suite.
- Test new syntax on a Ruby that needs transpilation. On newer Rubies, native support can hide a broken rewriter.
- Test polyfills with both refinements and core extensions.
- Use `spec/integration/` for loading behavior and third-party compatibility.
- For regression tests, verify that the test fails before applying the fix.

## Review guidelines

Before reporting a feature or fix as done, complete these checks.

1. Run `make` for linting and the default test suite.
2. Run `make test-all` when changing polyfills or core extensions.
3. Check both `rewrite` and `ast` modes when changing rewriters.
4. Check backward compatibility with supported Ruby versions and relevant alternative implementations.
5. Check for unintended runtime dependencies and changes to feature activation.
6. Report what you changed, what you checked, and what you did not check.

## Docs style

- Use ASD-STE100 Simplified Technical English and NN/g readability guidelines.
- Keep temporary and personal documents in `*.local.md` files (git-ignored). Use another location only when the user tells you to.
- Never modify user-facing documentation (including `README.md`, `CHANGELOG.md`, `SUPPORTED_FEATURES.md`, and `DEVELOPMENT.md`) unless explicitly instructed by the user. Always propose the changes and obtain approval before writing them.
