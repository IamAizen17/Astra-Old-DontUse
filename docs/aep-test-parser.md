# AEP Structural Test Parser

The repository contains a deliberately limited, read-only AEP forensic inspector at [tools/aep_inspector.py](../tools/aep_inspector.py).

## Run

```sh
python tools/aep_inspector.py path/to/project.aep --output report.json
python -m unittest discover -s tests -v
```

The inspector validates the RIFX header, big-endian form length, top-level chunk boundaries, odd-byte padding, and optional trailing XMP packet. It emits deterministic JSON with file/chunk hashes, byte offsets, chunk IDs, LIST type codes, and bounded UTF-8 strings.

## Deliberate limits

This is a research harness, not Astra's importer. It does not recursively decode LIST payloads, infer property semantics, edit projects, resolve media, execute expressions, or parse AEPX/FFX. LIST grammars must be established from controlled fixtures before recursive parsing is enabled. AEPX and FFX remain separate parser targets.

## Safety

The reader is read-only and enforces file, chunk, and string size limits. Malformed extents fail with a diagnostic. Unknown records are identified by offset and payload hash; their contents are not discarded by a future importer design.
