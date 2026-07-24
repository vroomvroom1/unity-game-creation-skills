# Standalone Unity CLI field notes

The CLI is experimental. Always query the installed binary before executing examples:

```sh
unity --version
unity changelog
unity --help
for command in auth build command doctor editor env install license logs pipeline projects releases status templates test; do
  unity "$command" --help || true
done
```

## Bootstrap commands

```sh
unity doctor --format json
unity env --format json
unity auth status --format json
unity license status --format json
unity auth login
unity license activate --personal --accept-eula --format json
unity releases --channel lts --architecture arm64 --format json
unity install --dry-run lts --architecture arm64 --format json
unity install lts --architecture arm64 --format json
unity templates list --format json
unity templates info <template-id> --format json
unity projects info --project-path <project> --format json
unity pipeline install --project-path <project> --format json
unity status --project-path <project> --format json
```

Flags vary by beta. If an example is rejected, use the corresponding help output and keep the same intent. Never run these calls in parallel: Hub SQLite locks are a known failure mode.

## Pipeline command pattern

Read `Library/PackageCache/com.unity.pipeline*/Documentation~` in the project. A minimal editor command looks like:

```csharp
using Unity.Pipeline.Commands;

[CliCommand("game.validate", "Validate generated game", MainThreadRequired = true)]
public static string Validate() => "{\"valid\":true}";
```

Use `[CliArg]` for inputs, keep generation idempotent, and make validation report missing references rather than mutating them. After scripts change:

```sh
unity command --project-path <project> recompile --format json
unity command --project-path <project> recompile_status --format json
unity list --project-path <project> --format json
unity command --project-path <project> game.validate --format json
unity command --project-path <project> eval --code 'new { scene = UnityEngine.SceneManagement.SceneManager.GetActiveScene().name }' --format json
```

`eval` is a Pipeline command in the observed beta, not necessarily a top-level command. Return primitive DTOs (`new { x = v.x, y = v.y, z = v.z }`) instead of raw Unity vectors/objects, which can create JSON self-reference errors.

## Verification recipe

Run EditMode and PlayMode separately and save result files. Close interactive editors first:

```sh
unity test <project> --mode EditMode --output TestResults/editmode.xml
unity test <project> --mode PlayMode --output TestResults/playmode.xml
unity logs --project-path <project> --format json
```

Build development first, exercise runtime commands, then build release with the Pipeline runtime disabled. Preserve command output and logs as evidence. Keep the skill generic: asset product IDs, scene coordinates, component names, and build paths are project inputs, not constants.
