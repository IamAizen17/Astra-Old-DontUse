# Luma Project Package Security

## Current state

The current Home and Projects library still stores lightweight project metadata in UserDefaults. Its .lumapjf import/export action currently serializes that metadata as JSON. The engine foundation also contains a directory-based package store, but the app library and file importer/exporter are not yet connected to it.

Do not describe the current .lumapjf file as encrypted, tamper-proof, or protected against reverse engineering.

## Security requirements

The native format must be portable, readable by Luma, versioned, and must not require a user password. The importer must treat every package as untrusted input.

Required protections:

1. Use a versioned binary container and compression to avoid exposing project data as a plain text document.
2. Validate the header, declared lengths, schema version, manifest, project identifiers, and every decoded model before accepting the package.
3. Apply strict decompression limits and reject oversized or malformed entries.
4. Resolve media only beneath the package's asset root. Reject absolute paths, traversal components, symlinks, and duplicate normalized paths.
5. Verify a SHA-256 digest to detect accidental corruption and mismatched payloads.
6. Save through a staging package and atomic replacement so interrupted writes do not destroy the previous project.
7. Keep import side effects inside the app sandbox. Never execute scripts, plugins, shaders, or code from an imported package.

## Portability and authenticity

Compression, binary encoding, and an unkeyed digest do not provide cryptographic authenticity. A malicious editor can change the payload and recompute an unkeyed digest.

A passwordless portable file also cannot be securely encrypted for every recipient using a secret that is available only to the app: if a decryption secret is embedded in the application, a determined reverse engineer can extract it. A device-only Secure Enclave key protects that device but prevents import on another device unless a separate key-transfer or account-sync mechanism is introduced.

Before claiming cryptographic tamper resistance, Luma needs a defined trust anchor, such as a developer signing key for publisher-authenticated assets, or an explicit account/key-sync design for user-owned projects. Neither should be simulated with a hard-coded secret.

## Anti-debugging

Anti-debugging is not a substitute for package validation or cryptographic integrity. The product should focus on safe parsing, sandboxing, integrity checks, and secure key management rather than claiming that local debugging can be prevented.
