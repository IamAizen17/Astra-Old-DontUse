# AEP Sample Forensic Inventory

> Status: preliminary structural inventory. This document records observations from the supplied sample `Fictic Edit Recreate(1).aep` as reported by the first recursive inspection. It is not a semantic decoding of every record. Counts and byte sizes must be reproduced against the original fixture before being treated as independently verified by a later parser implementation.

## Fixture identity

- Filename: `Fictic Edit Recreate(1).aep`
- Reported size: 9,200,841 bytes
- Reported SHA-256: `a37b39620f044237d98ca0a535f3a3a6535952bfb03e1d6831fef0b794620f6c`
- Container signature: `RIFX`
- Reported form type: `Egg!`
- Reported trailing XMP packet: 4,673 bytes

The original fixture must remain immutable. Never normalize, rewrite, or repair the source file during forensic inspection.

## Structural inventory

The prior recursive scan reported:

| Metric | Count |
|---|---:|
| Recursive chunk records | 131,493 |
| LIST structures | 19,524 |
| Non-LIST records | 111,969 |
| Maximum observed nesting depth | 13 |

These are observations for this one fixture, not format-wide constants. A parser must derive them from each input.

## Record-family observations

The following table records FourCC-like identifiers and observed occurrence/payload-size characteristics. A record identifier is not a semantic property name. Do not infer that `tdmn`, for example, means a particular After Effects property without corroborating fixtures or application-level evidence.

| Identifier | Occurrences | Observed payload size | Current interpretation |
|---|---:|---:|---|
| `tdmn` | 25,223 | 40 bytes | Unknown fixed-size record |
| `tdsb` | 14,788 | 4 bytes | Unknown 4-byte value |
| `tdsn` | 14,788 | Variable | Unknown variable-size record |
| `tdb4` | 10,829 | 124 bytes | Unknown fixed-size record |
| `cdat` | 10,619 | Variable | Opaque binary payload |
| `pard` | 6,786 | 148 bytes | Unknown fixed-size record |
| `tdum` | 4,015 | 8 bytes | Unknown 8-byte value |
| `tduM` | 4,015 | 8 bytes | Unknown 8-byte value |
| `NmHd` | 1,378 | 20 bytes | Unknown fixed-size record |
| `lhd3` | 685 | 52 bytes | Candidate header-like record; semantics unconfirmed |
| `ldat` | 316 | Variable | Opaque binary payload |

“Observed payload size” describes the prior scan's report, not a guaranteed schema. Confirm whether the measurement excludes the 8-byte chunk header, includes padding, or refers to a nested record's content before using it as a parser constraint.

## Readable strings and candidate content

The previous string scan reported these readable values:

- Composition-like name: `Avengers Doomsday - Cast Announcement (2026)_1080p.mp4 Comp 1`
- Effect-like labels: `Deep Glow 2`, `Drop Shadow`, `Fill`
- Marker-like labels: `Beat 1` through `Beat 58`
- View labels: `Front`, `Left`, `Top`, `Back`, `Right`, `Bottom`
- Folder-like label: `Solids`

These strings are candidate labels only. Until their containing chunk path, offsets, encoding, and owning object are documented, they must not be asserted to be a specific layer, effect instance, marker object, or folder record.

## Embedded metadata observations

The previous scan reported an embedded JSON/settings payload containing:

- `lutInterpolationMethod: 1`
- `ocioConfigurationFile: ACES 1.2`

It also reported an embedded ICC profile identified as `sRGB IEC61966-2.1`.

The next extraction pass must preserve the complete original payload, record its absolute offset and containing chunk path, identify its encoding, and validate parsed JSON/XML/profile data independently. Do not assume these values describe the entire project's working color space.

## Parser method required to reproduce the inventory

### 1. Immutable input and identity

1. Open the source read-only.
2. Record file length and SHA-256 before parsing.
3. Detect the actual signature and form type; do not trust the filename extension.
4. Keep all offsets absolute from byte zero.
5. Emit parser version, fixture hash, and scan options in every report.

### 2. Checked RIFX/chunk traversal

For each chunk, record at minimum:

- absolute header offset;
- four-byte identifier as raw bytes and escaped display text;
- declared payload length;
- payload start and end offsets;
- padding/alignment byte count and value, if present;
- parent chunk identifier and parent path;
- nesting depth;
- whether the payload was recursively interpreted or retained as opaque bytes;
- parse status and diagnostic.

Use checked arithmetic for every `offset + header_size + payload_length + padding` calculation. Reject ranges that exceed the containing parent or file. Apply configurable limits for file size, chunk count, nesting depth, string length, and decompressed data. Never allocate directly from an untrusted declared length.

### 3. LIST handling

A LIST-like record must be parsed only when its framing and nested boundaries are validated. Preserve the list type, child order, unknown children, and unparsed trailing bytes. Do not recursively parse arbitrary opaque payloads merely because they contain bytes resembling a chunk identifier.

### 4. Leaf payload preservation

For every leaf record, preserve the exact payload bytes or a content-addressed reference to them. Record a cryptographic hash, length, and source offset. Decoders should be non-destructive views over this raw record.

### 5. String extraction

For each candidate string, record encoding hypothesis, byte offset, byte length, decoded value, confidence, and containing record path. Keep the raw bytes. Avoid silently replacing invalid sequences or assuming every printable run is UTF-8.

### 6. Semantic decoding

A semantic decoder may be added only after controlled fixtures establish the record's meaning. Each decoder must state:
- the record path/context in which it is valid;
- field offsets, widths, byte order, and numeric representation;
- null/sentinel handling;
- units and enum mapping;
- version or feature constraints;
- evidence fixtures and expected decoded values.

Do not generalize a layout from one occurrence if other occurrences vary.

## Record-family research ledger

Each family below requires its own schema page and test vectors.

### `tdmn`

- Observation: 25,223 occurrences; reported 40-byte payload.
- Unknown: field boundaries, endianness, numeric types, owning object, and semantic meaning.
- Next experiment: group occurrences by parent path and compare payload bytes across controlled project edits. Determine whether records correlate with property identity, timing, or another repeated structure without presuming any one interpretation.

### `tdsb`

- Observation: 14,788 occurrences; reported 4-byte payload.
- Unknown: integer/float/enum/bitfield interpretation and signedness.
- Next experiment: inspect raw bytes and compare values in projects where exactly one candidate setting changes.

### `tdsn`

- Observation: 14,788 occurrences; variable-size payload.
- Unknown: internal framing, string or binary encoding, and relation to `tdsb`.
- Next experiment: compare sibling placement and payload lengths with paired `tdsb` records.

### `tdb4`

- Observation: 10,829 occurrences; reported 124-byte payload.
- Unknown: field layout and semantic owner.
- Next experiment: cluster by parent path, inspect repeated byte patterns, and build byte-diff fixtures.

### `cdat`

- Observation: 10,619 occurrences; variable-size payload.
- Unknown: whether each instance is scalar data, structured binary, compressed content, or a reference/data block.
- Next experiment: sample payload signatures, entropy, lengths, and parent contexts; preserve raw bytes regardless of recognition.

### `pard`

- Observation: 6,786 occurrences; reported 148-byte payload.
- Unknown: semantic meaning and field layout.
- Next experiment: compare records attached to known object contexts and one-change fixtures.

### `tdum` and `tduM`

- Observation: 4,015 occurrences each; reported 8-byte payloads.
- Unknown: numeric representation, case-sensitive distinction, and relationship.
- Next experiment: compare paired records byte-for-byte and test plausible numeric interpretations against controlled values. Keep the identifiers distinct.

### `NmHd`

- Observation: 1,378 occurrences; reported 20-byte payload.
- Unknown: header schema and object association.
- Next experiment: map each occurrence to parent path and adjacent records; test candidate identity/name hypotheses against actual application objects.

### `lhd3`

- Observation: 685 occurrences; reported 52-byte payload.
- Unknown: whether it is a layer/header structure and the meaning of every field.
- Next experiment: correlate with adjacent `ldat` records, layer count, layer type, and known layer metadata in controlled fixtures. The name alone is not proof of “layer header.”

### `ldat`

- Observation: 316 occurrences; variable-size payload.
- Unknown: content grammar and whether payload is inline data, a nested structure, or a reference.
- Next experiment: inspect signatures, parent/sibling structure, size distribution, and controlled layer-specific changes.

## Controlled fixture plan

One sample cannot establish a universal schema. Create minimal projects in After Effects and change one variable at a time. For each fixture, retain the source project, AE version, OS, project settings, exact edit procedure, before/after hashes, and expected visible result.

Minimum fixture groups:

1. Empty project and one composition.
2. One footage layer; then one solid, shape, text, null, camera, and light layer.
3. One property at a time: position, scale, rotation, opacity, anchor point, and 3D transforms.
4. Static property versus one keyframe versus two keyframes.
5. Linear, hold, Bezier, temporal ease, and spatial interpolation/tangents.
6. Each effect individually, then effect parameter changes.
7. Masks, paths, shape groups, text animators, parenting, track mattes, markers, expressions, and precompositions.
8. Proxies, interpretation settings, color management, audio, and render-queue settings.
9. Save the same fixture in each supported AE version and compare.

A candidate decoder is accepted only when it correctly decodes multiple fixtures and rejects malformed/truncated data safely.

## Required handoff output format

The full forensic extractor should eventually emit:

- `manifest.json`: fixture identity, parser version, totals, warnings.
- `chunk-tree.jsonl`: one record per chunk with offsets, parent path, lengths, padding, and depth.
- `chunk-index.csv`: searchable identifier and offset index.
- `payloads/`: exact opaque leaf payloads or content-addressed blobs.
- `strings.jsonl`: decoded string candidates with source offsets and confidence.
- `metadata/`: extracted XMP, JSON, ICC, and other recognized embedded metadata.
- `schemas/`: versioned schema definitions for confirmed record families.
- `decoded-project.json`: semantic AST with provenance back to raw records.
- `diagnostics.json`: malformed, unsupported, ambiguous, and unrecognized data.
- `REPORT.md`: human-readable findings, confidence, and unresolved questions.

## Confidence vocabulary

- **Observed**: directly measured from the fixture, such as an identifier, byte count, or literal byte sequence.
- **Decoded**: interpreted by a documented decoder and validated against independent evidence.
- **Inferred**: plausible interpretation with evidence, not yet proven.
- **Unknown**: no defensible semantic interpretation yet.
- **Unsupported**: recognized but not represented by the current semantic model.
- **Malformed**: violates validated structural constraints.

Never promote an inferred or unknown field to decoded status solely because a guessed interpretation looks reasonable.

## Current limitations

- This inventory reflects a single AEP fixture.
- Record-family names and counts do not establish semantic meaning.
- Exact per-occurrence offsets and payload bytes are not included in this preliminary document.
- The earlier structural parser was described as a first read-only inspector; it is not yet a complete semantic parser.
- No AEP writer or round-trip editing is claimed.
- FFX is a separate format and cannot be reverse-engineered from this AEP sample.
- The complete binary reinspection and generation of the full machine-readable extraction archive remain outstanding.

## Next work

1. Re-run the recursive scan against the immutable fixture and reproduce every reported count.
2. Generate per-occurrence offset and parent-path indexes for each identifier.
3. Extract all leaf payloads and hash them.
4. Decode embedded metadata and all candidate strings with offsets.
5. Build controlled fixtures and begin schema confirmation family by family.
6. Add each confirmed property family to the canonical interchange model and regression suite.
