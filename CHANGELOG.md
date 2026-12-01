# Change Log

## [1.0.8](https://github.com/upbeat-backbone-bose/redmine_plugin_computed_custom_field/releases/tag/v1.0.8) - 2026-12-01
### Added
- `SECURITY.md` describing the formula trust model, the supported Redmine
  branches and how to report a vulnerability.
- `.github/dependabot.yml` so that Dependabot tracks the GitHub Actions used
  by CI instead of scanning the repository for gems it does not ship.

### Changed
- Removed the retired Travis CI configuration (`.travis.yml`).
- Removed `test/gemfile_locks/`: those `Gemfile.lock` files were snapshots of
  the dependency trees of end-of-life Redmine releases (Rails 3.2 / 4.2 / 5.2)
  used only by Travis CI. Dependabot treated them as this project's own
  dependencies and reported 1334 advisories that could not be fixed, because
  the affected Rails versions are end of life. The plugin ships no gems of its
  own, so it no longer commits a dependency tree it does not own.
- CI now runs on `ubuntu-24.04` with `actions/checkout@v7` and tests the
  supported Redmine branches (7.0, 6.1, 6.0 and 5.1) on matching Ruby
  versions. The previous configuration targeted the retired `ubuntu-20.04`
  runner image and failed on every matrix entry.
- CI also runs the plugin UI (system) tests with headless Chrome on every
  supported branch. They were only ever executed by the retired Travis
  configuration, so the view, the JavaScript that enables the formula fields
  and the read-only handling of computed fields are now covered again.
- README compatibility matrix and installation instructions now point at this
  repository.

### Fixed
- The plugin could not be loaded on Redmine versions that do not eager load
  the plugin, which is every test and development environment. Redmine adds
  the plugin's `lib` directory to `Rails.autoloaders.main`, so the patch
  modules are Zeitwerk managed files with a pending autoload. The
  `unless defined?(...)` guards that were supposed to prevent a double load
  evaluated to true for those pending autoloads and therefore skipped the
  module definitions, which made the plugin abort with
  `uninitialized constant ComputedCustomField::ModelPatch`. The modules are
  now defined unconditionally and the side effects that attach them to the
  Redmine models moved into `ComputedCustomField.patch_models`, which is
  called from the plugin initializer and therefore re-applied after every
  code reload.
- `init.rb` uses `require` instead of `require_dependency`. The latter is
  deprecated since Rails 7.1, is scheduled for removal in Rails 9, and warns
  on every call under Redmine 6.1 and 7.0.
- A formula that could not be evaluated was silently accepted. The validation
  error was appended to the array returned by `ActiveModel::Errors#[]`, which
  is a throwaway array since Rails 6.1, so the error was lost. The error is
  now added through `ActiveModel::Errors#add`.
- The `20170205204732_convert_custom_fields` migration no longer builds its
  `UPDATE` statement by string interpolation; `field_format` is now quoted by
  ActiveRecord instead of being pasted into SQL.
- The `20170205204732_convert_custom_fields` migration no longer aborts when it
  actually converts something. The legacy `computed` field format does not
  exist any more, so `CustomField#format` returns nil and the `before_save`
  callback that calls `format.before_custom_field_save` raised
  `NoMethodError`. The rows are now written with `update_columns`, which also
  keeps the migration away from model callbacks and validations.
- Added regression tests for the patch wiring (idempotency, read-only
  attributes), the formula validator (syntax errors, unknown `cfs[]` ids), the
  available custom fields list (HTML escaping, scoping), the conversion
  migration, chained computed fields and a second patched model. Added
  integration tests asserting that only an administrator can write a formula.

## [1.0.7](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.7) - 2019-01-13
### Added
- Redmine 4.0.x support.

### Changed
- README.
- Refactor code.

### Fixed
- Tests.

### Removed
- hound.yml

## [1.0.6](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.6) - 2017-08-07
### Added
- Redmine 3.4.x support.

## [1.0.5](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.5) - 2017-03-21
### Changed
- PluginGemfile

## [1.0.4](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.4) - 2017-02-24
### Added
- pl translation from [Ralph Gutkowski](https://github.com/rgtk).

## [1.0.3](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.3) - 2017-02-20
### Added
- An additional information for available fields list.

## [1.0.2](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.2) - 2017-02-20
### Fixed
- Migration.

## [1.0.1](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.1) - 2017-02-20
### Fixed
- Migration.

## [1.0.0](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v1.0.0) - 2017-02-15
### Added
- New formula constructions `cfs[cf_id]`. Thanks to [ecanuto](https://github.com/ecanuto) for the idea.
- Tests.
- CHANGELOG.
- Redmine 2.5.x support.

### Changed
- Code has been rewritten from scratch.
- No backward compatibility with older versions.
- There is no separate computed format anymore. Custom field of any built-in format can be created as computed.
- README.

### Removed
- Old formula constructions `%{cf_id}`.
- Output formats.

## [0.0.8](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.8) - 2016-11-27
### Added
- Error handling to prevent internal server errors. From [swiehr](https://github.com/swiehr).
- zh  translation from [archonwang](https://github.com/archonwang).

### Changed
- README.

### Fixed
- Link formatting.

## [0.0.7](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.7) - 2016-08-29
### Added
- Markdown link format support.
- Grouping functionality for queries. From [plotterie](https://github.com/plotterie).

### Changed
- README.

### Fixed
- Typo in a custom field form. From [swiehr](https://github.com/swiehr).
- Error when validating DateTime.

## [0.0.6](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.6) - 2016-01-15
### Added
- Totalable support for Redmine 3.x.

### Fixed
- Error when trying to save iIssue from TimeEntry if Issue does not present.

## [0.0.5](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.5) - 2015-12-21
### Added
- Link output format.
- pt-br translation from [Adriano Ceccarelli](https://github.com/aceccarelli).

### Changed
- README.
- Error message about formula computing.

### Fixed
- Exclude Document class from list of classes for a patch.

## [0.0.4](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.4) - 2015-10-22
### Added
- Boolean and Percentage output formats.
- TimeEntry callbacks to re-save Issue.
- fr translation from [Atmis](https://github.com/Atmis).

### Removed
- Tests examples

### Fixed
- Bug when formula validation

## [0.0.3](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.3) - 2015-09-23
### Added
- String and Datetime output formats.
- Query filter options.

### Fixed
- Formula validation is evaluated in proper context.

## [0.0.2](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.2) - 2015-09-20
### Added
- Int and Float output formats.
- en translation.
- es translation from [lublasco](https://github.com/lublasco).
- Formula validation.

### Changed
- List of classes for a patch.
- README.
- Excluded CF own id from available fields list.

### Removed
- Groups of custom fields from creation form.

### Fixed
- Conversion error when formula computation

## [0.0.1](https://github.com/annikoff/redmine_plugin_computed_custom_field/releases/tag/v0.0.1) - 2015-08-13
### Added
- Base functionality.
