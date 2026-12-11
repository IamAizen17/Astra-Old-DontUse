#!/usr/bin/env python3
"""Read-only, bounded structural inspector for binary After Effects AEP files.

This is a research/test harness, not a semantic importer. It intentionally does
not infer property meaning or recursively parse arbitrary LIST payloads.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any


class ParseError(ValueError):
    pass


@dataclass(frozen=True)
class Limits:
    max_file_bytes: int = 512 * 1024 * 1024
    max_chunks: int = 1_000_000
    max_chunk_bytes: int = 256 * 1024 * 1024
    max_string_bytes: int = 1 * 1024 * 1024


def _sha256(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def _read_chunk_table(data: bytes, start: int, end: int, limits: Limits) -> list[dict[str, Any]]:
    chunks: list[dict[str, Any]] = []
    offset = start
    while offset < end:
        if len(chunks) >= limits.max_chunks:
            raise ParseError(f"chunk-count limit exceeded at offset {offset}")
        if end - offset < 8:
            raise ParseError(f"truncated chunk header at offset {offset}")
        chunk_id = data[offset:offset + 4].decode("latin-1")
        size = int.from_bytes(data[offset + 4:offset + 8], "big", signed=False)
        if size > limits.max_chunk_bytes:
            raise ParseError(f"chunk {chunk_id!r} at {offset} exceeds chunk-size limit")
        payload_start = offset + 8
        payload_end = payload_start + size
        if payload_end < payload_start or payload_end > end:
            raise ParseError(f"chunk {chunk_id!r} at {offset} exceeds container extent")
        padded_end = payload_end + (size & 1)
        if padded_end > end:
            raise ParseError(f"missing odd-byte pad for chunk {chunk_id!r} at {offset}")
        payload = data[payload_start:payload_end]
        record: dict[str, Any] = {
            "id": chunk_id,
            "header_offset": offset,
            "payload_offset": payload_start,
            "payload_size": size,
            "payload_sha256": _sha256(payload),
            "padded_end_offset": padded_end,
        }
        if chunk_id == "LIST":
            if size < 4:
                record["list_type_error"] = "LIST payload shorter than four-byte type"
            else:
                record["list_type"] = payload[:4].decode("latin-1")
        if chunk_id == "Utf8" and size <= limits.max_string_bytes:
            try:
                record["utf8"] = payload.decode("utf-8").rstrip("\x00")
            except UnicodeDecodeError:
                record["utf8_error"] = "payload is not valid UTF-8"
        chunks.append(record)
        offset = padded_end
    if offset != end:
        raise ParseError(f"chunk stream ended at {offset}, expected {end}")
    return chunks


def inspect_bytes(data: bytes, limits: Limits = Limits()) -> dict[str, Any]:
    if len(data) > limits.max_file_bytes:
        raise ParseError(f"file-size limit exceeded: {len(data)} > {limits.max_file_bytes}")
    if len(data) < 12:
        raise ParseError("file is shorter than the 12-byte RIFX header")
    if data[:4] != b"RIFX":
        raise ParseError("not a recognized binary AEP RIFX container")
    declared_size = int.from_bytes(data[4:8], "big", signed=False)
    if declared_size < 4:
        raise ParseError("RIFX form size is smaller than the four-byte form type")
    declared_end = 8 + declared_size
    if declared_end > len(data):
        raise ParseError("declared RIFX extent exceeds physical file length")
    form_type = data[8:12].decode("latin-1")
    chunks = _read_chunk_table(data, 12, declared_end, limits)

    trailing = data[declared_end:]
    trailing_metadata: dict[str, Any] | None = None
    if trailing:
        if trailing.startswith(b"<?xpacket") and b"<?xpacket end=" in trailing[-128:]:
            trailing_metadata = {
                "kind": "xmp-packet",
                "offset": declared_end,
                "size": len(trailing),
                "sha256": _sha256(trailing),
                "terminator_present": True,
            }
        else:
            trailing_metadata = {
                "kind": "unclassified-trailing-bytes",
                "offset": declared_end,
                "size": len(trailing),
                "sha256": _sha256(trailing),
                "terminator_present": False,
            }

    return {
        "schema": "astra.aep-inspector/1",
        "format": "aep-rifx",
        "confidence": "high",
        "file": {"size": len(data), "sha256": _sha256(data)},
        "container": {
            "signature": "RIFX",
            "endianness": "big",
            "declared_form_size": declared_size,
            "declared_end_offset": declared_end,
            "form_type": form_type,
        },
        "chunks": chunks,
        "trailing_region": trailing_metadata,
        "summary": {
            "top_level_chunk_count": len(chunks),
            "list_count": sum(c["id"] == "LIST" for c in chunks),
            "chunk_ids": sorted({c["id"] for c in chunks}),
            "list_types": sorted({c["list_type"] for c in chunks if "list_type" in c}),
        },
        "limitations": [
            "Only the validated top-level RIFX chunk stream is parsed.",
            "LIST payloads are inventoried by type but not recursively decoded.",
            "Chunk identifiers and payload hashes do not establish semantic property meaning.",
            "AEPX and FFX require separate format-specific parsers.",
        ],
    }


def inspect_file(path: Path, limits: Limits = Limits()) -> dict[str, Any]:
    size = path.stat().st_size
    if size > limits.max_file_bytes:
        raise ParseError(f"file-size limit exceeded: {size} > {limits.max_file_bytes}")
    return inspect_bytes(path.read_bytes(), limits)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path)
    parser.add_argument("-o", "--output", type=Path)
    parser.add_argument("--max-file-bytes", type=int, default=Limits.max_file_bytes)
    args = parser.parse_args(argv)
    try:
        result = inspect_file(args.file, Limits(max_file_bytes=args.max_file_bytes))
    except (OSError, ParseError) as exc:
        print(f"aep-inspector: {exc}", file=sys.stderr)
        return 2
    rendered = json.dumps(result, indent=2, ensure_ascii=False) + "\n"
    if args.output:
        args.output.write_text(rendered, encoding="utf-8")
    else:
        sys.stdout.write(rendered)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
