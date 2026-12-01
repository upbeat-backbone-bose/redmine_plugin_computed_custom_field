# Security Policy

## Supported versions

The plugin follows the upstream Redmine support policy: only the Redmine
branches that still receive upstream security fixes are supported.

| Redmine | Supported | Notes |
| ------- | --------- | ----- |
| 7.0.x   | yes       | Rails 8.1, Ruby >= 3.2 |
| 6.1.x   | yes       | Rails 7.2, Ruby >= 3.2 |
| 6.0.x   | yes       | Rails 7.2, Ruby >= 3.1 |
| 5.1.x   | best effort | End of life upstream; use only if you cannot upgrade |
| <= 4.2  | no        | End of life upstream, no upstream security fixes |

The CI matrix (`.github/workflows/redmine-plugin-tests.yml`) tests every
supported branch.

## Reporting a vulnerability

Please report suspected vulnerabilities privately through GitHub's
[private vulnerability reporting](https://github.com/upbeat-backbone-bose/redmine_plugin_computed_custom_field/security/advisories/new)
on this repository rather than by opening a public issue. Include a
description, the affected Redmine version, and a reproduction if possible.

You can expect an acknowledgement within a few working days.

## Trust model: formulas are code

This plugin evaluates **Ruby source code** taken from the `formula` attribute
of a custom field. That is the documented feature, not a bug, but it is
important to understand the consequences:

* **Only Redmine administrators can write a formula.** Custom fields are
  managed exclusively by `CustomFieldsController`, which is guarded by
  `before_action :require_admin`. There is no other write path — the
  `formula` / `is_computed` attributes are not exposed through the public
  REST API, and non-administrators cannot reach the custom field form.
* **A formula runs with the privileges of the Redmine process.** It is
  evaluated with `eval` in the context of the record being saved (an issue,
  project, user, version, time entry, group or enumeration) and in the
  context of the custom field itself during validation. A formula can
  therefore read any attribute of the record, and it can call any Ruby
  method available to the process.
* **Formulas are re-evaluated on every save.** The `before_validation`
  callback recomputes all computed custom fields whenever an affected record
  is saved, regardless of who saved it. A formula that is slow, blocks, or
  allocates unbounded memory will therefore degrade the application for
  every user, not only for the administrator who wrote it.
* **Errors are caught, not fatal.** Evaluation errors are converted into a
  validation error on the record. `exit`/`exit!` inside a formula is *not*
  safe: `exit!` terminates the worker process immediately.

Practical guidance for administrators:

* Treat formula editing the same way you would treat editing application
  code: restrict custom-field administration to trusted administrators, and
  review formulas before they are deployed to production.
* Keep formulas cheap. Avoid unbounded loops, network calls, and filesystem
  access.
* Prefer referring to values through `cfs[<id>]` and plain attribute
  access over anything that touches the process internals.

## Dependencies

The plugin ships **no gems of its own** — it has no `Gemfile`, no
`gemspec`, and no vendored libraries. At runtime it uses only the Rails /
Redmine APIs provided by the host installation, so its effective dependency
tree is exactly Redmine's.

Consequences worth knowing:

* Keeping the plugin secure means keeping the **Redmine installation**
  patched. Redmine pins its own dependency tree (for example
  `doorkeeper ~> 5.8.2`, `sqlite3 ~> 2.9.4`, `net-imap ~> 0.6.1` on the
  7.0 branch); some upstream advisories are only fixed by a Redmine release
  that lifts those pins.
* This repository deliberately does **not** commit `Gemfile.lock` snapshots
  of Redmine's dependency tree. Doing so created a second, stale source of
  truth that was scanned by Dependabot as if it were the plugin's own
  dependency set — producing well over a thousand advisories for gems the
  plugin never shipped, most of them for end-of-life Rails versions that
  cannot be patched at all. The historical snapshots lived in
  `test/gemfile_locks/` and were only consumed by a Travis CI configuration
  that no longer existed; both have been removed.

## GitHub repository security features

* Dependabot security updates are enabled, and Dependabot tracks the
  `github-actions` ecosystem (see `.github/dependabot.yml`).
* Code scanning (CodeQL) runs on every push and pull request.
* Secret scanning and secret push protection are enabled.
