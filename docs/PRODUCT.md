# Luma - Video Editor: Product Foundation

## Product goal

Build a capable mobile-first video and motion-graphics editor for Android and iOS/iPadOS, with editing workflows that remain usable on budget Android devices.

## Product principles

1. **Editor-first.** The editor workspace is the first product surface. Home and library screens follow after the editor foundation.
2. **Budget-device-first.** Memory, thermal load, startup cost and preview resolution must scale down gracefully.
3. **Shared editing semantics.** A project must behave consistently on Android and Apple platforms.
4. **Progressive capability.** Device tiers may change preview quality and cache budgets, not project meaning or final edit results.
5. **Honest capability states.** UI must not imply media import, rendering, persistence or export works before integration.
6. **Non-destructive editing.** Editing operations will be represented as reversible project commands.

## Supported platforms

- Android phones and tablets.
- iPhone and iPad.

No browser, web application or desktop web target is planned.

## Performance baseline

The primary reference tier is an entry-level Android device with 4 GB RAM. Use adaptive preview resolution, bounded frame caches, limited background concurrency, lazy asset loading and memory-pressure handling. 60 FPS is a target for lightweight timeline interaction, not a guarantee for every composition or device.

## First UI milestone exclusions

Production decoding, GPU compositing, export, cloud sync, accounts, plugin execution, AI features, Home dashboard and project library. These follow after the editor workspace UI is reviewed.