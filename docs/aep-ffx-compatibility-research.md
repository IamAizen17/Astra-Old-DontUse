# After Effects Interchange Research: AEP, AEPX, AET, and FFX

**Status:** Research and design contract. No parser or importer is implemented by this document.

## 1. Objective

Astra must be designed from the beginning to import existing After Effects work. Compatibility is a first-class architecture requirement that affects the project model, property system, effects, animation, media pipeline, expressions, fonts, color management, and UI.

The target is not merely to read filenames or display a layer list. The importer must recover as much editable project semantics as possible, preserve unsupported information, identify missing dependencies, and report exactly what could not be represented or rendered.

We will build an extensible compatibility layer around a canonical, versioned Astra interchange model. The AEP and FFX readers remain separate format-specific parsers that map into this model. They must not be collapsed into one parser because the formats have different structures and meanings.

## 2. File formats are distinct

| Extension | Meaning | Known structure / role | Planned Astra support |
|---|---|---|---|
| `.aep` | After Effects project | Binary project format; RIFF-family RIFX container in documented community reverse-engineering work | Primary binary project importer |
| `.aepx` | XML project | Text-based XML; some information remains hex/binary encoded | XML project importer, mapped to same canonical model |
| `.aet` | Project template | Template project based on AE project structure | Later template import, subject to fixture evidence |
| `.ffx` | Animation preset | Reusable selected layer properties, keyframes, effects, and possibly expressions | Separate preset parser and application engine |
| `.jsx` | ExtendScript source | Script, not a project or preset | Not part of AEP/FFX parser; later controlled import/automation research |
| `.jsxbin` | Compiled script | Not a project or preset; format/runtime compatibility is separate | Not in initial interchange scope |
| `.mogrt` | Motion Graphics template | Separate packaging and host model | Separate future research; not treated as AEP or FFX |

Adobe documents AEP as binary, AEPX as text-based XML, and AET as a project template. Adobe describes FFX as reusable collections of layer properties, effects, keyframes, and expressions. These distinctions determine the parser boundaries.

## 3. Research findings: AEP / AEPX

### 3.1 Binary AEP container

Current community research identifies binary AEP as a big-endian RIFX-style chunk container, commonly beginning with the `RIFX` signature and an AE-specific form type. This is a research lead, not a complete public Adobe specification.

AEP research has identified chunk-oriented data for project items, compositions, footage, layers, properties, effects, keyframes, markers, masks, text, render settings, and other state. Chunk names, ordering, optionality, endianness, version differences, and nested payload semantics require evidence from real files.

**Parser requirements:**
- Validate magic, form type, declared file size, chunk boundaries, alignment, nesting depth, and all arithmetic before allocation or reads.
- Enforce file-size, chunk-count, recursion-depth, string-size, and allocation budgets.
- Preserve unknown chunks and original ordering in the raw parse tree.
- Distinguish unknown-but-preserved data from understood-but-unsupported features.
- Reject malformed/truncated/overlapping chunks without out-of-bounds access.
- Never rewrite the source file during import.
- Record version markers and parser confidence for each decoded construct.
- Do not assume every integer is big-endian merely because the outer container is RIFX; mixed-endian fields have been reported in specific chunk payloads.
- Do not assume unknown chunks are safely discardable. Some AE chunk sequences are order-sensitive.

### 3.2 AEPX XML

AEPX is text-based XML, but not all content is human-readable: Adobe documents hex-encoded binary information within XML. It is useful as a second input surface and as a diagnostic fixture, but must not be treated as a complete plain-text interchange model.

Requirements:
- Use a hardened XML parser with DTD/external entity processing disabled.
- Enforce size, nesting, attribute, and text limits.
- Preserve unknown elements/attributes and opaque encoded payloads.
- Map understood structures to the same canonical AST used by AEP.
- Do not assume AEPX is the primary or lossless format for all project data.

### 3.3 AEP semantic coverage

The importer must discover and classify at least these domains:

1. Project metadata, version, project settings, root folders.
2. Folder hierarchy and project item identity.
3. Footage items, sequences, proxies, interpretation, paths, and missing media.
4. Composition dimensions, pixel aspect, frame rate, duration, display start, work area, color settings.
5. Layer identity, order, type, source, timing, in/out, stretch, start time, switches, labels, comments.
6. Transform properties, anchor points, coordinate systems, 2D/3D flags, parenting, auto-orientation.
7. Property groups, static values, animated values, units, dimensions, and interpolation.
8. Keyframes, temporal ease, spatial tangents, roving, hold/linear/Bezier interpolation.
9. Effects, match names, parameter groups, enabled state, order, and opaque plugin payloads.
10. Masks, mask paths, modes, feather, expansion, opacity, and keyframes.
11. Shape contents, vector paths, fills, strokes, gradients, operators.
12. Text documents, animators, fonts, paragraph/character styling, and box/point text.
13. Cameras, lights, 3D layers, material and renderer-specific options.
14. Track mattes, blending, adjustment layers, guide layers, shy/solo/lock/visibility.
15. Markers, comments, expressions, Essential Properties/Graphics where present.
16. Render queue and output settings, clearly separated from core composition semantics.
17. Color management, footage interpretation, proxies, and output module metadata.

The presence of a field in a parser AST does not prove Astra can render it. Import support and native execution support must be reported separately.

## 4. Research findings: FFX

### 4.1 Semantics

An FFX is an animation preset, not a project. Adobe describes presets as reusable combinations of selected layer properties, effects, keyframes, and expressions. Some presets contain no animation; behavior presets can use expressions.

Adobe's current scripting API documents `savePreset(path)` and `applyPreset(path)` operations in supported API versions. This provides a way to create controlled reference fixtures from After Effects, but does not disclose the complete FFX binary specification.

### 4.2 Separate parser and application pipeline

Proposed pipeline:

`FFX bytes -> bounded container/record parser -> FFX AST -> preset semantic model -> compatibility validation -> target-layer mapping -> transactional application -> undo command`

The FFX parser must not assume the file serializes the same structures or chunk vocabulary as AEP. AEP, AEPX, and FFX can share semantic model types after decoding, but their byte-level parsers remain independent.

### 4.3 FFX coverage targets

- Preset identity and metadata when present.
- Selected property paths and property-group hierarchy.
- Static property values and dimensionality.
- Keyframe time/value data and interpolation.
- Temporal ease and spatial tangents where encoded.
- Effect match names, order, parameter values, and opaque effect payloads.
- Expression source and expression-enabled state, without executing during parsing.
- Text animator/property groups and selector data.
- Pseudo-effect identifiers and required schema metadata.
- Version markers and unknown records.
- Target compatibility: layer type, property availability, effect availability, and required host capabilities.

### 4.4 Applying presets

Parsing and applying are separate operations. The application engine must:
- Preview the changes before commit when the preset affects many properties.
- Map source property paths to Astra property IDs using versioned match-name mappings.
- Preserve unsupported records in the imported preset object.
- Report missing effects, unsupported expressions, unavailable properties, and dropped/retained data.
- Apply all supported changes atomically as one undoable command.
- Support apply-to-selected-layer(s) semantics and validate target layer types.
- Avoid silently changing layer timing, dimensions, or unrelated values.
- Allow users to choose whether to offset preset keyframes relative to the current playhead or preserve absolute preset-relative timing, once confirmed by fixtures and AE behavior tests.

## 5. Canonical interchange model

Create a versioned, platform-independent AST/domain model that is not tied to the current AEP chunk layout or FFX record layout.

Core model areas:
- Project, folder, asset, footage interpretation, composition.
- Layer and typed layer-source variants.
- Property group, typed property, value, units, keyframe, interpolation, temporal ease, spatial tangent.
- Effect instance, match name, parameter schema, opaque payload.
- Mask, shape graph, text document, camera, light, marker, track matte.
- Expression source and evaluation status.
- Color profile/interpretation, audio stream, proxy, render settings.
- Unknown/opaque payload and source-format provenance.

Every imported object should carry:
- Stable Astra ID.
- Original source identifier where available.
- Source format and version.
- Original property/chunk/record path.
- Support status: fully mapped, mapped with approximation, preserved opaque, unsupported, malformed.
- Diagnostic messages and conversion decisions.

Do not use raw AE IDs as Astra IDs without namespace and collision handling. Preserve source IDs in provenance.

## 6. Lossless-first import and compatibility reporting

Import must be non-destructive and must never silently discard unknown data.

Use three distinct layers:
1. **Raw document:** source bytes or immutable source reference, chunk/element tree, original order, opaque payloads.
2. **Canonical semantic model:** understood editable project/preset concepts.
3. **Astra runtime model:** features Astra can currently evaluate and render.

An unsupported effect can be preserved in the imported project while being marked unavailable in the runtime. The UI should show its name, original parameters if decoded, and a clear unavailable state. It must not be silently removed.

Every import produces a compatibility report:
- Parsed objects and counts.
- Supported features.
- Approximated features and exact conversion behavior.
- Preserved but not executable data.
- Unsupported or malformed records.
- Missing media/fonts/plugins.
- Warnings that may affect visual fidelity.
- Whether saving in Astra's native format will preserve source-format opaque data.
- Whether export back to AE is supported for the imported constructs (initially not promised).

Astra's native project format must preserve provenance and opaque data through ordinary edits and saves. A later AEP writer must be a separate, explicitly tested project.

## 7. Versioning and parser architecture

- Detect AE version/build from file metadata where possible; do not infer it from extension.
- Maintain a compatibility matrix by AE version, OS, and feature domain.
- Use format adapters: AEP binary, AEPX XML, FFX preset, and later AET.
- Share semantic mapping helpers only after the raw format-specific parse.
- Keep parser code in a separate C++20 library with no UI, GPU, media decoder, or platform dependency.
- Use a stable internal C ABI only if parser access across language boundaries requires it; prefer direct native integration in the engine.
- Keep raw parse, semantic mapping, validation, and application as separate modules.
- Make parser upgrades additive and fixture-driven.
- Preserve unknown chunks/records so future parser versions can reinterpret old imports.

## 8. Security and robustness

Treat AEP, AEPX, and FFX as untrusted input. Projects may contain malformed lengths, recursive structures, oversized strings, corrupt media references, hostile XML, or unexpected payloads.

Required protections:
- Bounded reads and checked arithmetic.
- Resource budgets and cancellation.
- No code execution during parse.
- Never evaluate imported expressions during import or preview without a separately designed sandbox.
- Never load arbitrary native plugins from imported projects.
- Validate all paths and prevent path traversal during asset extraction.
- No automatic network fetch of missing footage, fonts, plugins, or models.
- No automatic execution of scripts embedded or referenced by a project.
- Fuzz tests, malformed corpus, mutation tests, and parser crash isolation.
- Keep original input unchanged and import into a temporary staging project; commit to the user's project only after validation.

## 9. Reference fixture program

The user will provide an AEP sample. It should be treated as a controlled fixture, not the only source of truth. We need a growing matrix of small, deliberately constructed After Effects projects and presets.

### AEP fixture progression

1. Empty project and one composition.
2. Solid, null, footage, image, audio, text, and shape layers.
3. Folder hierarchy, multiple compositions, nested compositions.
4. Transform values, parenting, 2D/3D, anchor points.
5. Static properties and one keyframe per property type.
6. Linear, hold, Bezier, temporal ease, spatial path, roving.
7. Built-in effects with one parameter changed at a time.
8. Adjustment layers, blending, track mattes, masks and animated mask paths.
9. Text documents, text animators, fonts, paragraph/box text.
10. Cameras, lights, 3D renderer features.
11. Expressions, Essential Properties, markers, proxies, image sequences.
12. Color management, render queue, missing footage, third-party effects.
13. Projects saved from multiple AE releases and operating systems.
14. Large projects and deliberately malformed/corrupted files.

### FFX fixture progression

1. One static transform property.
2. One animated transform property.
3. Multiple properties and mixed interpolation.
4. One native effect with one parameter changed at a time.
5. Multiple effects and ordering.
6. Text animator and selector presets.
7. Expression-driven behavior preset.
8. Presets targeting different layer types.
9. Presets with unavailable third-party effects.
10. Presets saved across AE versions.

For each fixture, record AE version/build, OS, creation steps, expected property values, keyframe times, effect match names, and a rendered/reference result where possible. Change one variable at a time to identify field semantics. Preserve fixture originals and hashes.

## 10. Compatibility tiers

Expose support per feature, not one misleading global "AEP supported" badge.

- **Tier 0: Recognized** — file/container validated and metadata identified.
- **Tier 1: Structural import** — project tree, compositions, assets, layers, and timing decoded.
- **Tier 2: Editable import** — transforms, properties, keyframes, masks, text/shape data represented.
- **Tier 3: Visual parity for supported subset** — preview/export match reference renders within defined tolerances.
- **Tier 4: Round-trip preservation** — supported constructs and unknown opaque records survive import, save, and re-export without unintended loss.

Track AEP, AEPX, and FFX tiers independently. Do not claim universal compatibility until a published fixture matrix supports it.

## 11. Existing research leads and licensing review

Potential research references:
- Adobe supported formats and project documentation.
- Adobe After Effects scripting/UXP APIs for controlled fixture generation and applying/saving presets.
- `py-aep`: active Python project parser/editor with documented coverage and explicit limitations.
- `dot-aep`: read-only Rust RIFX parser and typed AST.
- `aftereffects-aep-parser`: Go RIFX parser.
- `AEP-Tools`: parser and partial writer research.
- Public FFX internals notes: useful experimental leads, not an authoritative complete specification.

These projects are research references, not automatic dependencies. Before reusing code or schemas, inspect the exact source, license, maintenance, test corpus, security posture, supported AE versions, and language/toolchain fit. Astra's implementation target remains C++20. Do not copy code with incompatible licenses or assume a third-party parser is production-ready.

## 12. Decisions still requiring the supplied AEP/FFX samples

- Exact AEP form/chunk variants and version markers present in the user's real files.
- Whether samples contain compressed or opaque payloads and which chunks are mixed-endian.
- Which layer/effect/property features dominate actual target projects.
- Whether FFX uses a consistent record/container model across AE versions.
- How expressions and pseudo effects are encoded and referenced.
- Which fields can be round-tripped without AE rewriting or normalization.
- How unknown chunk ordering must be retained for valid output.
- Whether AEP export is a near-term goal or import-only for initial releases.

Do not write a serializer or promise write-back before these are answered.

## 13. Research sources

### Adobe official sources
- [Supported file formats](https://helpx.adobe.com/after-effects/desktop/get-started/supported-file-formats/supported-file-formats.html)
- [After Effects project types and AEPX notes](https://helpx.adobe.com/mena_en/after-effects/desktop/work-with-projects/after-effects-projects/projects.html)
- [Effects and animation presets](https://helpx.adobe.com/ca/after-effects/desktop/apply-effects-and-animation-presets/effects-and-animation-presets/effects-animation-presets-overview.html)
- [After Effects UXP Layer API](https://developer.adobe.com/after-effects/uxp/after-effects-api/layer)
- [After Effects UXP CompItem API](https://developer.adobe.com/after-effects/uxp/after-effects-api/compitem)
- [After Effects scripting guide: Layer.applyPreset](https://ae-scripting.docsforadobe.dev/layer/layer/)
- [After Effects scripts](https://helpx.adobe.com/after-effects/desktop/automate-in-after-effects/automate-animation/scripts.html)

### Community parser and reverse-engineering research
- [py-aep documentation](https://forticheprod.github.io/py-aep/)
- [dot-aep read-only parser](https://github.com/virtualritz/dot-aep)
- [aftereffects-aep-parser (Go)](https://github.com/boltframe/aftereffects-aep-parser)
- [AEP-Tools](https://github.com/ChenxingM/AEP-Tools)
- [After Effects Internals Guide: FFX](https://ken-eizo.github.io/after-effects-internals-guide/persistence/ffx/)

Community research is subject to independent verification against real files and target AE versions.


## 14. First real-world AEP fixture: structural baseline

**Fixture:** user-supplied `Fictic Edit Recreate.aep`  
**Size:** 9,200,841 bytes  
**SHA-256:** `a37b39620f044237d98ca0a535f3a3a6535952bfb03e1d6831fef0b794620f6c`  
**Inspection mode:** read-only byte inspection; no source bytes modified or uploaded to the repository.

### 14.1 Container observations

- The file begins with the four-byte signature `RIFX`.
- The next four bytes decode as a big-endian form-size field (`0x008c5280`).
- The form type at offset 8 is `Egg!`.
- The first chunk begins at offset 12 and is `svap`; subsequent observed top-level chunk IDs include `head`, `nhed`, `nnhd`, `adfr`, `LIST`, `qtlg`, `mrid`, `acer`, `cpid`, `dwga`, `pcms`, `Utf8`, `PwCs`, `pdvc`, `wsns`, `wsnm`, `fcid`, and `oacc`.
- The declared RIFX form ends at byte offset 9,196,168. A 4,673-byte XMP packet follows that boundary and ends with an XMP packet terminator. The parser must therefore distinguish the declared container extent from valid trailing metadata instead of assuming every byte after the form header belongs to the same chunk stream.
- The XMP packet identifies Adobe XMP metadata. This observation does not establish the semantics of any AEP chunk.

### 14.2 Top-level LIST types observed

The top-level LIST records in this fixture contain the following four-byte list types: `Pefl`, `EfdG`, `gpuG`, `sfnm`, `CPPl`, `ExEn`, `Fold`, `LSIf`, `LRdr`, and `PTRE`.

The file contains many nested LIST records. A bounded exploratory walk found repeated list-type candidates including `tdbs`, `tdgp`, `Nmrd`, `list`, `Gide`, `Ewst`, `sspc`, `parT`, `SLay`, `otst`, `otky`, `Layr`, `om-s`, `omks`, `shap`, `OvG2`, `Item`, `aRbs`, `CLay`, `CpS2`, `CapS`, `mrst`, `mrky`, `pnts`, `Pin `, `CLRS`, and `mnfo`.

Frequently encountered chunk IDs include `tdmn`, `LIST`, `tdsb`, `tdsn`, `tdb4`, `cdat`, `Utf8`, `pard`, `tdum`, `tduM`, `NmHd`, `pdnm`, `fvdv`, `fiop`, `ftts`, `foac`, `fiac`, `fipc`, `fifl`, `lhd3`, `tdpi`, `tdps`, `gdta`, `ldta`, `ldat`, `pgui`, `fnam`, `pprf`, `CsCt`, `otda`, `shph`, `omtn`, `CprC`, `blsv`, and `blsi`.

These are **observed identifiers, not decoded property definitions**. Counts from a generic recursive LIST walk are provisional: some nested byte ranges do not satisfy the generic chunk-boundary assumptions, so the walker must use list-type-specific grammar before treating every candidate as a valid child sequence. In particular, eight candidate nested ranges failed the exploratory boundary check. Do not turn a raw four-character code into a semantic claim without corroborating fixtures or authoritative behavior.

### 14.3 Text and project-content observations

The file contains thousands of `Utf8` chunks. Readable strings include composition/layer-like labels, media-derived names, markers such as `Beat 1` through `Beat 96`, view labels, export preset text, locale strings, and serialized color/profile metadata. The presence of a readable string does not by itself prove its owning object or property path; ownership must be reconstructed from its containing record hierarchy and references.

### 14.4 Parser requirements added by this fixture

1. Parse the RIFX header and validate the declared form extent independently of the physical file length.
2. Support trailing XMP as a separately recognized metadata region when validated; do not scan it as RIFX chunks.
3. Preserve original byte offsets, chunk order, raw payloads, and unknown IDs.
4. Parse LIST type codes before selecting a child grammar. Never recursively parse arbitrary payload bytes merely because they occur inside a LIST.
5. Record malformed/unknown subtrees as opaque byte ranges with diagnostics, not as fatal errors if the surrounding container remains safely navigable.
6. Add hard limits for file size, nesting depth, chunk count, string length, allocation, and total parse work.
7. Build a property inventory from verified owning records and compare it with the AE UI/API behavior. A four-character chunk inventory is not a property inventory.

### 14.5 Read-only test-parser milestone

The first test parser is a **forensic structure inspector**, not the production importer. It should:
- accept AEP/AEPX/FFX files as untrusted inputs and identify format by validated content, not extension alone;
- emit deterministic JSON containing file identity, format/version confidence, byte ranges, container/list/chunk hierarchy, raw payload hashes, strings, unknown records, warnings, and parse limits reached;
- preserve raw payload bytes in a sidecar or fixture bundle without interpreting unknown payloads;
- provide golden tests for valid files, truncation, oversized lengths, integer overflow, odd-byte padding, nested LIST boundaries, trailing XMP, invalid encodings, and fuzz-generated malformed inputs;
- never execute expressions, scripts, plugins, or embedded code;
- remain separate from the C++20 production parser until the canonical model and format grammars are approved.

A single AEP sample cannot establish complete property coverage or universal compatibility. This fixture is the first baseline; further controlled samples must vary one feature/property at a time and be compared with the originating After Effects version.


### 14.6 Structural inspector implementation status

A first read-only Python forensic inspector now exists in the repository:
- `tools/aep_inspector.py`
- `tests/test_aep_inspector.py`
- `docs/aep-test-parser.md`

It validates the RIFX header and declared extent, parses the top-level big-endian chunk stream with odd-byte padding, inventories LIST type codes, hashes payloads, bounds UTF-8 extraction, and identifies a validated trailing XMP packet. It intentionally does not recursively decode LIST payloads or claim semantic property support.

**Local verification:** 9 unit tests passed. The CLI was also run against the supplied AEP and reported 31 top-level chunks, 10 top-level LIST records, and a 4,673-byte trailing XMP packet. The harness is a structural test tool only; the semantic parser, AEPX reader, FFX reader, and production importer remain unimplemented.

## Sample forensic inventory

The preliminary structural observations for the supplied `Fictic Edit Recreate(1).aep` fixture are recorded separately in [AEP Sample Forensic Inventory](aep-sample-forensic-inventory.md). That document deliberately distinguishes observed chunk identifiers/counts from confirmed semantic meanings. It is a research ledger, not a claim that every property has been decoded.
