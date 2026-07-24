---
name: unity-asset-store-import
description: Acquire and import Unity Asset Store packages into a Unity project with explicit user consent, repeatable Package Manager/editor fallbacks, and art-pipeline validation. Trigger when a project needs a Store asset pack, sprites, materials, character art, or pixel-art import settings.
---

# Unity Asset Store Import

This skill handles the boundary the Unity CLI does not cover: Asset Store acquisition is a browser/Package Manager operation, while project import and configuration can be automated. It is deliberately asset-agnostic; pass a product URL/ID, required art roles, and any license constraints.

## Consent and acquisition

1. Open the product URL in the browser and have the user sign in, add the asset to My Assets, and accept the Asset Store license/EULA. Treat “free” as a price, not as permission to skip terms. Record the package name, product ID, publisher, URL, and license/credit text.
2. In Unity Package Manager > My Assets, sign in if needed, download the package, and import it into the project. Prefer the visible UI because it is supported and auditable.
3. If Package Manager accessibility is unreliable, use an editor-side fallback that calls the Asset Store download service through Unity's internal APIs, then `AssetDatabase.ImportPackage(path, false)`. Use reflection only as a last resort, log the product ID/path, and set a terms-accepted flag only after the user has explicitly accepted the terms. Do not scrape or bypass authentication.

## Normalize the imported art

- Inspect the package contents and choose art by role (player, terrain, hazard, checkpoint, goal), not by hardcoded folder names. Fail validation with the missing role and an actionable path.
- For crisp pixel art, set each relevant `TextureImporter.filterMode = Point`, `textureCompression = Uncompressed`, `mipmapEnabled = false`, and a project-appropriate `spritePixelsPerUnit` (commonly 16/32/Pixel Adventure-style). Call `SaveAndReimport`, then verify settings after import.
- Keep source packages under `Assets/` and avoid editing vendor files. Put project-specific prefabs, animation controllers, and metadata in a separate folder. Preserve the publisher's attribution/license in README.
- Generate prefabs and scene references from stable asset GUIDs or validated paths; do not depend on the currently selected object or import order.

## Verification

Run a project validation command that checks the selected sprites/materials, import settings, missing scripts, collision layers, and scene references. Open the scene or take a screenshot when visual scale/filtering matters. See `references/asset-store-fallback.md` for a safe fallback outline and an audit checklist.
