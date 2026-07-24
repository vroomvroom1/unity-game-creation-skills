# Development runtime boundary

The Pipeline package can expose a local runtime endpoint for development verification. Treat it as a test harness, never as a release feature.

## Editor setup

Find `Unity.Pipeline.RuntimePipelineManager` in the scene or project settings and set, for development only:

```csharp
manager.enableInBuilds = true;
manager.autoStart = true;
manager.port = 0; // choose an available port
```

Register runtime-only commands with `[CliCommand("game.runtime-state", RuntimeOnly = true)]`. Keep them read-only except for narrowly scoped reset/respawn actions. Commands should return small JSON DTOs containing state, position, grounded, checkpoint, and goal status.

## Smoke test

1. Launch the development `.app` and focus it once; wait for `<app-root>/.unity-pipeline-runtime-port`.
2. Read the descriptor, verify the app path/PID is current, then run `unity command --runtime-path <app> game.runtime-state --format json`.
3. Call reset/respawn, verify the returned state, and use `eval` or a controlled test action to reach the goal. Confirm the state becomes `Won` and repeated finish triggers are idempotent.
4. Kill only the explicit development process after testing. Move stale descriptor files to a temporary directory instead of recursively deleting directories.

For release, set `enableInBuilds=false` before building. Launch the release and assert the descriptor never appears; if it does, fail the build and inspect package/runtime initialization before shipping.
