# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.7.2] - 2026-12-06

### Fixed

- The shadowing check no longer flags `Contents.m`. Toolboxes ship one per
  folder for `help` and `ver`, which read it as text; nothing calls it, so it
  cannot run during the analysis. Before, any project bundling a toolbox (for
  example the ECB's BEAR) stopped with `mlock:resolve:shadowsMatlab` because
  `toolbox/matlab` has files of the same name. Real shadows are still caught.

## [0.7.1] - 2026-12-05

### Security

- Git provenance no longer builds a shell command from the project folder name.
  The folder now reaches `git -C` through an environment variable, so quotes,
  `$(...)`, backticks or `%VAR%` in the name can neither run commands nor be
  expanded. Before, a crafted folder name could run commands on Linux/macOS,
  and on Windows a name containing `%VAR%` silently lost its git block.
- The pre-commit lint hook (`tools/run_matlab_hook.py --mode lint`) passes file
  names to MATLAB through an environment variable instead of pasting them into
  MATLAB code, so a quote in a file name cannot break out and run as code.

### Fixed

- `mlock.status` and `mlock.update` accept entry points that `mlock.lock` stored
  as absolute paths (entries outside `ProjectRoot`). Before, they failed with
  `missingEntry`.

## [0.7.0] - 2026-12-05

### Security

- `resolve` (and so `lock`, `status`, `update`, `audit`) no longer runs code from
  the project it analyzes. It used to put the project first on the MATLAB path
  before `requiredFilesAndProducts`, so a project file named like a core MATLAB
  function (`exist.m`, `which.m`, `fileparts.m`, `unique.m`, ...) or a class
  folder on a built-in type (`@char`) ran inside the analysis. Such files are now
  detected before the path changes, and resolution stops with
  `mlock:resolve:shadowsMatlab`. Copies of toolbox functions (e.g. `nanmean.m`)
  are not flagged.

### Added

- `AllowShadowing` option on `resolve`, `lock`, `update`, `status` and `audit`
  (default `false`) to proceed, with a warning, for a trusted project that
  shadows core functions.

## [0.6.2] - 2026-12-05

### Fixed

- Windows 8.3 short paths (e.g. `C:\Users\ABCDEF~1\...`, common under `tempdir`)
  no longer make every project file look external. `absPath` now expands short
  names, so a lock made from a short-path root pins the project files instead of
  recording none.
- `mlock.verify` no longer reports OK for a lock that pins nothing. A missing,
  malformed or empty `files` list now raises `mlock:verify:badLock` or
  `mlock:verify:emptyLock`, and `mlock.lock` refuses to write a lock with no
  project files (`mlock:lock:noFiles`). Before, such a lock passed any tampering.

## [0.6.1] - 2026-08-02

### Added

- `CleanPath` option on `mlock.lock` / `mlock.resolve` / `mlock.update` (default
  `false`): resolves against a factory-default path (MathWorks toolboxes only)
  plus the project, so unrelated projects on the MATLAB path cannot leak into
  `external_files`. Turns the foreign-externals *warning* into a *prevention*.

## [0.6.0] - 2026-08-02

### Added

- `mlock.update` — re-resolves and rewrites a lock in place using its own stored
  entry points, Extra patterns, and hashing policy (the fix for `status` drift).
- `mlock.audit` — one call runs verify + status + check and returns a single
  pass/fail; the reproducibility gate to drop in CI or a replication script.
- Git provenance: when the project is in a git repo, the lock records a `git`
  block (`commit`, `branch`, `dirty`) so it ties to an exact source revision.
  New `Git` option on `mlock.lock` (default `true`) opts out; omitted entirely
  for non-git projects.

### Changed

- `resolve` now warns (`mlock:resolve:foreignExternals`) when a required file
  resolves outside **both** the project and `matlabroot` — a strong signal of an
  unbundled dependency or a polluted MATLAB path leaking stray files into
  `external_files`. Exposed as `res.foreignFiles` for programmatic checks.

## [0.5.0] - 2026-08-01

### Added

- `mlock.version()` — the package version as a single source of truth in code.
- Lockfiles now record a `generator` block (`{name: "mlock", version: …}`) so a
  lock states which tool version produced it. The test suite cross-checks
  `mlock.version()` against `CITATION.cff` so they cannot drift.
- Toolbox packaging: `tools/package_toolbox.m` builds a distributable
  `mlock-<version>.mltbx` (installs as a MATLAB Add-On), and a `release.yml`
  workflow attaches it to each GitHub Release on tag push.

## [0.4.0] - 2026-07-31

### Added

- `mlock.status` — re-resolves the project from the lock and reports
  dependency-**set** drift (added/removed files and products, product version
  changes), complementing `mlock.verify` (content drift).
- `CONTRIBUTING.md`, a pull-request template, and issue forms (bug / feature).
- `examples/sample_project/` — a runnable project demonstrating lock/verify/check.
- Code coverage: CI uploads a Cobertura report to Codecov (scoped to the
  `+mlock` package), plus a `codecov.yml` and a coverage badge in the README.

### Changed

- **Lockfile schema_version 3.** `entry_points` are now stored **relative to the
  project root** (previously absolute — this removes a machine-specific path /
  username leak and lets `mlock.status` re-resolve on any checkout), and the
  `Extra` glob patterns are recorded under a new `extra` field.

## [0.3.0] - 2026-07-31

### Changed

- **BREAKING: renamed the project and package `matlabdeps` → `mlock`.** Call
  sites move from `matlabdeps.lock/verify/check/resolve` to `mlock.*`; error
  identifiers are now `mlock:*`; the lock schema id is `mlock-lock` and the
  default lockfile is `mlock.lock.json`.

### Fixed

- Code Analyzer: removed redundant brackets on single-element `Extra` arguments
  in the test suite (`NBRAK1`).

## [0.2.2] - 2026-07-31

### Changed

- Docs: mention `uv lock` -> `uv.lock` alongside npm and Cargo as a lockfile
  analogue (README and `lock` docstring).

## [0.2.1] - 2026-07-31

### Fixed

- `resolve` now refuses to infer a `ProjectRoot` that is only a filesystem/drive
  root (e.g. sibling top-level entry points reducing to `C:`), which would have
  scanned an entire drive and misclassified toolbox files as project files. It
  raises `mlock:resolve:rootTooShallow` asking for an explicit
  `ProjectRoot`. ([#2](https://github.com/hmorao95/mlock/issues/2))

## [0.2.0] - 2026-07-31

### Added

- `NormalizeNewlines` option on `mlock.lock` (default `true`): text files
  are hashed with newlines folded to LF, so locks verify across Windows/Unix.
- `Timestamp` option on `mlock.lock` (default `true`): set `false` for
  byte-reproducible lockfiles with no diff churn.
- `RequireSameProductVersions` option on `mlock.check` to fail on product
  version mismatches, not just missing products.
- `hash` policy block in the lockfile (`algorithm`, `normalize_newlines`) so
  `verify` re-hashes exactly as the lock was written.
- Internal helpers: `commonAncestor`, `isTextFile`, `normalizeNewlines`,
  `matlabRelative`, `expandMatlabRoot`.
- `.gitattributes` pinning LF for text sources and marking binary assets.

### Changed

- `ProjectRoot` now defaults to the **common ancestor of all entry points**, and
  every entry's folder is added to the path during resolution.
- `external_files` is now always an array of objects (was a string array when
  `HashExternal=false`).
- External toolbox paths are stored as `$MATLABROOT/...` instead of absolute
  machine-specific paths.
- Products are sorted by name for stable lockfile diffs.
- `verify` re-hashes using the lock's recorded newline policy and now also
  verifies hashed external files.

### Fixed

- Multi-entry-point projects spanning folders no longer silently drop the
  dependencies of entry points other than the first.
- Text-file hashes are line-ending independent, eliminating false "drift" when a
  repo crosses between Windows (CRLF) and Unix (LF).
- Lockfiles no longer embed machine-specific absolute paths (username leak).

## [0.1.0] - 2026-07-31

### Added

- Initial `+mlock` package: `lock`, `verify`, `check`, `resolve`.
- Automatic dependency resolution via
  `matlab.codetools.requiredFilesAndProducts`, with SHA-256 file pinning and a
  MATLAB release / product-version snapshot written to `mlock.lock.json`.
- `Extra` glob option to pin data/config files code analysis cannot discover.
- Unit test suite (`tests/testMlock.m`).
- GitHub Actions CI (`matlab-actions/setup-matlab` + `run-tests`) on Linux and
  Windows.
- pre-commit hooks: file hygiene, plus MATLAB tests (pre-push) and an advisory
  Code Analyzer report.
- MatNWB-style docstrings on all functions.
- README with usage, lockfile format, and layout.
