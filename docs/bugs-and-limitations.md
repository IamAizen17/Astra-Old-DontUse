# Bugs and Limitations

This is the authoritative defect and known-limitation ledger. Do not delete historical defects after fixing them. Move verified fixes to **Patched** with root cause, change, commit, and regression evidence.

## Status definitions

- **Open:** Reproduced or confirmed; no verified fix.
- **Investigating:** Evidence is being collected; root cause may be unknown.
- **Blocked:** Cannot proceed because of a specific external or technical dependency.
- **Patched:** Fix implemented and verified by relevant checks.
- **Known limitation:** Current product or platform constraint, not necessarily a defect.

## Entry template

### BUG-XXXX: Short title

- **Status:** Open / Investigating / Blocked
- **Severity:** Critical / High / Medium / Low
- **Affected version/commit:**
- **Platform/device:**
- **First observed:**
- **Reproducibility:** Always / Intermittent / Unknown
- **Environment:**
- **Symptoms:**
- **Steps to reproduce:**
- **Expected:**
- **Actual:**
- **Evidence:** Logs, crash report, test, screenshot, trace, sample project.
- **Root cause:** Confirmed cause only. If unknown, say unknown.
- **Possible causes:** Ranked hypotheses, each labeled unconfirmed.
- **Fix plan:**
- **Regression coverage:**
- **Workaround:**
- **Related files/issues:**

### Patched record fields

- **Verified fix:**
- **Actual root cause:**
- **Files/components changed:**
- **Commit/PR:**
- **Tests and exact results:**
- **Platforms/devices verified:**
- **Residual limitations:**

## Open bugs

No Astra implementation bugs have been confirmed yet. The repository was empty at documentation initialization. Add defects here when actual code or a reproducible workflow exposes them.

## Investigations and architecture risks

### RISK-0001: Cross-backend shader semantic differences

- **Status:** Investigating
- **Severity:** High
- **Affected areas:** Metal, Vulkan, Android OpenGL ES, effect packages
- **Symptoms/risk:** A shader that compiles for one backend may use resource bindings, memory models, precision, or features unavailable on another.
- **Possible causes:** Vulkan-specific GLSL constructs, unsupported SPIR-V capabilities, mismatched texture formats, precision differences, or translation limitations.
- **Mitigation:** Define a strict portable shader subset, validate each target, run backend conformance tests, and allow explicit native variants.
- **Verification required:** Same effect fixtures compiled and compared on all advertised backends.

### RISK-0002: Mobile memory pressure

- **Status:** Investigating
- **Severity:** High
- **Affected areas:** frame cache, decoded media, GPU textures, AI models, export
- **Symptoms/risk:** App termination, dropped frames, allocation failure, or long stalls on low-memory devices.
- **Possible causes:** Unbounded caches, duplicated pixel buffers, oversized intermediate targets, concurrent model residency, and retained GPU resources.
- **Mitigation:** Bounded pools, deadline scheduling, cancellation, memory-pressure callbacks, proxy media, on-demand AI model loading, and device-specific quality profiles.
- **Verification required:** Long-session stress tests on representative physical devices, including the 4 GB low-end baseline.

### RISK-0003: Preview/export divergence

- **Status:** Investigating
- **Severity:** High
- **Affected areas:** render graph, color management, temporal effects, media timestamps
- **Symptoms/risk:** Export differs from preview in order, frame timing, color, alpha, effects, or source selection.
- **Possible causes:** Separate composition evaluators, preview-only shortcuts, proxy/original mismatch, timestamp rounding, and backend-specific behavior.
- **Mitigation:** Shared composition semantics, deterministic frame evaluation, golden-frame tests, and explicit export-quality policy.
- **Verification required:** Automated frame-by-frame comparison across preview and export for representative projects.

## Known limitations

### LIMIT-0001: No implementation baseline yet

- **Status:** Known limitation
- **Scope:** Entire application
- **Description:** The new Astra repository was empty when the documentation foundation was created. This document describes intended architecture and known risks, not shipped capabilities.
- **Next action:** Establish build skeleton, then replace this note with verified implementation status.

### LIMIT-0002: Aether Rendering reuse not yet audited

- **Status:** Known limitation
- **Scope:** Rendering subsystem
- **Description:** A separate repository/project called Aether Rendering was mentioned, but its exact repository identity and source tree have not yet been confirmed in the accessible repository inventory. Existing Aether_Editor source is a separate potential reference.
- **Next action:** Confirm source location and access, inspect code/dependencies/licenses/tests, and populate `docs/rendering-reuse.md`. Do not claim code was reused until migrated and tested.

## Patched

No Astra bugs have been patched yet. When a fix is verified, move its full entry here and preserve the actual root cause and test evidence.
