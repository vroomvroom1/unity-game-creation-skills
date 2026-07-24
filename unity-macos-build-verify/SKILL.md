---
name: unity-macos-build-verify
description: Produce and verify Unity development and release builds for macOS, including Apple Silicon architecture checks, Pipeline runtime smoke tests, launch checks, and release security boundaries. Trigger for Unity macOS build, packaging, CI smoke test, or “can I launch and play the app?” requests.
---

# Unity macOS Build Verify

Use this after a Unity project has a deterministic generator and tests. It separates a debuggable development build from the user-facing release, verifies the native bundle, and leaves evidence that the app launches without a developer runtime endpoint.

## Build workflow

1. Confirm the active scene and Build Settings through an editor validation command. Ensure the macOS target and architecture are explicit. Use `unity build --help` for the installed syntax; a typical call supplies `--target StandaloneOSX`, an execute method, `--output-path`, `--architecture arm64`, and `--allow-dirty-build` when the project intentionally has uncommitted generated files.
2. Development build: enable `Unity.Pipeline.RuntimePipelineManager` only for development, set `autoStart=true` and `port=0`, and build to a separate directory (for example `Builds/Development/Game.app`). Use `BuildOptions.Development | AllowDebugging`.
3. Launch the development app, wait for its `.unity-pipeline-runtime-port` descriptor, and call read-only state plus controlled reset/respawn commands. Exercise a goal transition and inspect logs. Treat stale descriptors as untrusted: check PID/path, remove or move only the explicit stale file, and relaunch.
4. Release build: set `enableInBuilds=false` (and disable any runtime command registration), save, build to the final path, then restore the editor preference if needed. This matters even when package docs describe a compile-time gate: verify the shipped app, not just the source setting.

## Verification gates

- `file <app>/Contents/MacOS/<executable>` includes an arm64 slice; check bundle identifier, version, and executable presence.
- `open <app>` launches cleanly. Manually or with an approved UI tool verify movement, every jump binding, camera bounds, hazard/pit death, checkpoint respawn, finish/replay, restart, and quit.
- No `.unity-pipeline-runtime-port` appears in the release app after launch; no runtime command endpoint is reachable.
- Parse editor/player logs and fail on Unity errors. Save test result files and a short README with CLI/editor/package versions, controls, build paths, and known limitations.

## Common failure recovery

Use `unity logs` and `unity doctor` before changing code. Close interactive editors before CLI tests/builds to avoid project locks. If `unity open` hands off to an empty editor shell, launch the installed editor binary directly with `-projectPath <path>` only as a fallback. If a generic CLI build cannot express a required option, expose a project `[CliCommand]`/execute method and invoke it through the supported Pipeline command surface; do not revert to deprecated Hub headless flags.

The reusable smoke-check helper is `scripts/check_macos_build.sh`; it only reads an explicit app path and optional runtime descriptor path.
