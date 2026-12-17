# Luma - Video Editor: Product Foundation

## Product goal
Build a capable mobile-first video and motion-graphics editor that remains usable on budget Android phones while providing a consistent workflow on iOS and the Web.

## Product principles
1. Editor-first workflow. The editor workspace is the core product; Home and library surfaces follow.
2. Budget-device-first. Memory, thermal load, startup cost and preview resolution must scale down gracefully.
3. Shared editing semantics. A project must behave consistently across platforms.
4. Progressive capability. Device tiers may change preview quality and cache budgets, not project meaning or edit results.
5. Honest capability states. UI must not imply import, rendering, persistence or export works before integration.
6. Non-destructive editing. Once the command/history layer exists, user operations must be undoable.

## Platforms
Android, iOS/iPadOS and modern desktop/mobile browsers. The initial UI is shared through React Native Web; media and GPU work remain behind platform adapters.

## Performance baseline
The primary reference tier is an entry-level Android device with 4 GB RAM. Use adaptive preview resolution, bounded frame caches, limited background concurrency, lazy asset loading and memory-pressure handling. 60 FPS is a target for lightweight timeline interaction, not a guarantee for every composition or device.

## First UI milestone exclusions
Production decoding, GPU compositing, export, cloud sync, accounts, plugin execution, AI features, Home dashboard and project library.