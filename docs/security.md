# Security, Privacy and Supply-Chain Requirements

## 1. Untrusted inputs

Treat all imported project packages, media, presets, effect packages, model packages, scripts, expressions, fonts, archives, and external metadata as untrusted.

- Validate lengths, offsets, dimensions, nesting depth, paths and declared versions.
- Bound memory and CPU use during parsing and decoding.
- Reject path traversal, archive bombs and unsafe symlinks.
- Verify checksums and signatures where defined.
- Do not load executable plugin code from packages without an explicit sandbox/security design.
- Do not execute imported expressions automatically.
- Fuzz parsers and package validators.

## 2. Native engine

- RAII and explicit ownership.
- Avoid unchecked pointer arithmetic and integer overflow.
- Validate all buffer sizes before allocation/copy.
- Use sanitizers and static analysis.
- Define GPU resource lifetimes and synchronization.
- Prevent exceptions crossing platform boundaries.
- Keep diagnostics useful without logging private media or secrets.

## 3. AI and privacy

- On-device inference is preferred.
- Cloud inference is optional and opt-in when user media leaves the device.
- Clearly disclose data transfer, retention, and provider.
- Never upload project/media content without authorization.
- Record model provenance and license.
- Validate model outputs and resource usage.
- Avoid model packages with executable payloads.

## 4. Dependencies and licensing

- Review license and redistribution terms before integrating a library, model, shader, font, codec, sample, or asset.
- Maintain a dependency inventory and license notices.
- Review FFmpeg build configuration and codec licensing before distribution.
- Do not copy proprietary Adobe code, assets, fonts, logos, or protected artwork.
- Public feature documentation may inform independent implementation; record references.

## 5. Secrets and user data

Never commit API keys, access tokens, signing keys, private certificates, real user media, private project files, or production environment files. Use approved secret storage and redacted logs.
