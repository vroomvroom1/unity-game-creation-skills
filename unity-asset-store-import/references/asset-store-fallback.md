# Asset Store fallback and audit checklist

Use the normal Package Manager My Assets flow first. The following is a design outline for a project editor command when the UI cannot be operated reliably; exact internal types differ by editor version and must be discovered by reflection in that editor.

1. Require an explicit `productId` and a local package path or download destination.
2. Confirm in the task log that the user accepted the Asset Store terms. Only then, and only for this request, set the internal download service's terms-accepted state.
3. Invoke the internal download service's product download method, wait for the package file, and log the resolved path and byte size.
4. Import with `AssetDatabase.ImportPackage(packagePath, false)` and wait for `AssetDatabase.IsAssetImportWorkerProcess()`/refresh to settle.
5. Re-read every selected `TextureImporter`, set point filtering, uncompressed texture data, no mipmaps, and the requested PPU, then `SaveAndReimport`.
6. Validate that required roles resolve to assets and that no vendor file was overwritten.

Observed Unity 6000 behavior used an internal `ServicesContainer` and `AssetStoreDownloadManager`, with a nonpublic `Download(long)` method. Treat this as a version-specific fallback, not a stable API. If it cannot be found, stop and use Package Manager rather than bypassing authentication or terms.

## Audit record

Record:

- product name, URL, product ID, publisher, package version, and import date;
- the user-confirmed terms/credit source;
- package path and SHA-256 if reproducibility matters;
- selected art roles and their GUIDs/paths;
- texture import settings before/after and validation output.

Put a concise credit/license note in the project's README. Do not redistribute the `.unitypackage` in a reusable skill.
