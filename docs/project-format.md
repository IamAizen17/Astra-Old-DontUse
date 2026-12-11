# Project Format Specification

**Status:** Proposed. The extension and binary layout are not finalized. Do not write production files until the schema and migration strategy are approved.

## 1. Goals

- Portable across supported platforms and future desktop clients.
- Durable across app upgrades.
- Safe to parse as untrusted input.
- Supports large media without embedding all media in the database.
- Supports atomic save, recovery, migration and asset relinking.
- Separates authoritative project data from regeneratable caches.

## 2. Proposed package

Proposed extension: `.astraproject`.

Conceptual contents:
- `manifest.json`: package version, project ID, schema version, app compatibility, asset inventory and checksums.
- `project.sqlite`: authoritative relational project data.
- `Assets/`: imported or linked media according to user-selected storage policy.
- `Attachments/`: optional user-provided project attachments.
- `Cache/`: disposable thumbnails, waveforms, proxies and other regeneratable metadata; may be excluded from portable exports.

Exact directory/archive format and naming rules require a versioned specification.

## 3. Database principles

- SQLite with WAL mode.
- Foreign keys enabled and validated.
- Transactional edits and migrations.
- Stable IDs for projects, compositions, layers, assets, effects and keyframes.
- Explicit schema version.
- Atomic package writes and crash recovery.
- Integrity check on open/recovery where appropriate.
- Do not store GPU handles, backend objects or transient in-flight jobs.
- Do not put large regeneratable render caches inside SQLite.

## 4. Time and animation

Store frame rate as a rational number. Use integer ticks or frame-addressed values with explicit timebase. Preserve source-media time separately from composition time. Avoid float seconds as the canonical representation for keyframes and edits.

## 5. Asset integrity and portability

- Stable asset references.
- Optional content hashes.
- Explicit missing/offline asset state.
- Safe relative paths inside package.
- No path traversal or untrusted symlink escape.
- Asset relinking UI and diagnostics.
- Validate media size and metadata before decoding.
- Portable projects must include all assets they claim to embed.

## 6. Migration rules

- Every schema change increments version.
- Migrations are deterministic and transactional.
- Preserve unknown data where feasible.
- Back up before destructive migration.
- Test migration from every supported prior schema.
- Never silently drop layers, effects, keyframes, or assets.
- Roll back cleanly on failure.

## 7. Open decisions

- Archive/container format.
- Whether project SQLite is directly inside the package or extracted into an app-managed project directory.
- Asset embedding versus references by default.
- Encryption and password-protection requirements.
- Cloud sync conflict model.
- Cache folder policy and cleanup.
