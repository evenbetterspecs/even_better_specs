# Even Better Specs

RuboCop cops for the [Even Better Specs](https://evenbetterspecs.github.io) guidelines, with a CLI
that runs in any project, including Rails apps that do not have `rubocop` in their Gemfile.

## Usage

Install the gem globally (do **not** add it to the Gemfile) and run it from the project root:

```sh
gem install even_better_specs
even_better_specs            # checks every *_spec.rb
even_better_specs spec/models
even_better_specs -a         # autocorrect what can be autocorrected
even_better_specs --diff     # only lines changed since HEAD, plus untracked specs
even_better_specs --diff=develop   # only lines changed since develop (e.g. a whole branch)
```

Do not use `bundle exec`, because the gem is not in the Gemfile. The CLI accepts all `rubocop` options.
It runs with its own config only, so the project's `.rubocop.yml` (if any) is ignored.

`--diff[=BASE]` reports only offenses that start on a line added or changed since `BASE` (default `HEAD`),
so you are judged on what you wrote, not on the file's legacy. Without paths it inspects the changed spec
files; with paths it inspects those and still filters by the diff. The exit code counts only the reported
offenses. An offense that starts on an unchanged line (e.g. an existing `describe` around your new code) is
not reported. It cannot be combined with autocorrect, which would rewrite lines outside the diff.

## Rules

| Guideline | Cop |
|---|---|
| Describe what you are testing | `RSpec/DescribeClass`, `EvenBetterSpecs/DescribeMethod` |
| Use contexts | `RSpec/ContextMethod`, `RSpec/ContextWording` (`when`) |
| Factories, not fixtures | `EvenBetterSpecs/FactoriesNotFixtures`, `EvenBetterSpecs/FactoryOverCreate` (flags `Model.create!`, `Model.new(...).save` and `Model.find_or_create_by!`, except on the described class) |
| Leverage described class | `RSpec/DescribedClass` |
| Use subject | `EvenBetterSpecs/UseSubject` |
| Short description | `EvenBetterSpecs/ShortDescription` (`Max: 100`) |
| Group expectations | `EvenBetterSpecs/GroupExpectations` |
| All possible cases | `EvenBetterSpecs/AllPossibleCases` (flags a `describe` with a single `context`; reported as `info`, so it does not fail the run) |
| Request vs controller specs | `EvenBetterSpecs/RequestSpecs` |
| Use route helpers | `EvenBetterSpecs/RouteHelpers` (flags path strings in request specs; reported as `info`, so it does not fail the run) |
| Expect vs should syntax | `EvenBetterSpecs/ExpectSyntax` |
| Redundant require | `EvenBetterSpecs/RedundantRequire` (autocorrectable) |
| Instance double over double | `RSpec/VerifiedDoubles` |
| Let's not | `EvenBetterSpecs/NoLet` |
| Avoid hooks | `EvenBetterSpecs/NoHooks` |
| Don't use shared examples | `EvenBetterSpecs/NoSharedExamples` |
| Self-contained examples | `EvenBetterSpecs/NoHelperMethods` (examples do not call methods defined in the spec file) |
| Stub environment variables | `EvenBetterSpecs/StubEnv` (flags writes to `ENV`) |
| Create only the data you need | `EvenBetterSpecs/CreateOnlyNeededData` (`*_list` above `Max: 2`), `EvenBetterSpecs/RepeatedAttributesToTrait` (the same literal attribute passed to the same factory `Min: 3` times in a file; reported as `info`, so it does not fail the run) |

"Mock external dependencies" and "Stub HTTP requests" cannot be detected statically. For HTTP, use
`WebMock.disable_net_connect!` in `spec_helper.rb` so unstubbed requests fail.

## Development

```sh
bundle install
bundle exec rspec
```
