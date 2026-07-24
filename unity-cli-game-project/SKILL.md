---
name: unity-cli-game-project
description: Use the standalone experimental Unity CLI to bootstrap, inspect, automate, test, and build a Unity game project. Trigger for requests to create or modify a Unity game, install an editor/template or Pipeline package, expose editor commands, or run Unity CLI tests and builds.
---

# Unity CLI Game Project

Use this skill when a Unity task should be reproducible from a shell and survive across projects. It turns the CLI's current help output into the source of truth, creates deterministic editor automation, and leaves a project with tests and a documented build path.

## Operating rules

- Find the CLI first (`command -v unity` or the project's configured path) and record `unity --version`. This skill targets the standalone Unity CLI, not deprecated Hub headless flags.
- Read `unity changelog`, `unity --help`, and help for every top-level command before scripting. The beta surface changes; do not assume a subcommand or flag from memory. Prefer `--format json`/NDJSON and check exit codes.
- Serialize CLI calls. Concurrent beta invocations can lock Hub's SQLite database. Close unrelated Unity editors before project-wide tests or builds.
- Ask the user to complete browser login, CAPTCHA, EULA, or Personal-license consent when required. Never automate consent or bypass Asset Store terms.
- Keep project generation idempotent: derive objects, prefabs, settings, and build scenes from a single editor command that can be rerun safely.

## Bootstrap workflow

1. Run `unity doctor`, `unity env`, `unity auth status`, and `unity license status`. If unauthenticated, run `unity auth login`; activate Personal only after the user has authorized it (`unity license activate --personal --accept-eula`, using installed help for exact flags).
2. Query `unity releases`, select the current LTS matching the host architecture (arm64 on Apple Silicon), preview with `unity install --dry-run`, install it, and pin the resolved editor with the CLI's current editor-default command.
3. Inspect `unity templates list` and `unity templates info`; create the official 2D template. If the destination contains an existing `.git`, create in a `mktemp -d` sibling and copy only generated Unity contents into the repository, preserving Git files.
4. Confirm with `unity projects info`. Install the Pipeline package with `unity pipeline install --project-path <project>` and verify with `unity status`/`unity pipeline list`.
5. Read the installed `com.unity.pipeline` documentation before writing commands. Use `[CliCommand]` and `[CliArg]` attributes for project-specific operations such as `game.generate`, `game.validate`, and a platform build fallback. Discover commands after domain reload (`unity command recompile`, then `recompile_status`).

## Project automation pattern

Create an editor-side generator that:

- imports/configures assets, creates or updates the scene, prefabs, physics layers, camera, UI, and Build Settings;
- validates required references and reports actionable errors instead of silently repairing bad data;
- is deterministic and safe to run repeatedly;
- exposes read-only runtime state plus controlled reset/respawn commands only in development builds.

For a 2D platformer, keep gameplay in small components (`PlayerController2D`, animation, session/state, respawn/checkpoint, hazard, goal, camera) and use Input System controls with jump buffering, coyote time, air control, death idempotency, and a finish state. Keep presentation data (sprite names, PPU, layers, scene coordinates) configurable rather than tied to one asset pack. See `references/cli-command-matrix.md` for command patterns and known failure modes.

## Test and handoff loop

- Run EditMode and PlayMode tests through `unity test <project> --mode EditMode|PlayMode --output <results>`; inspect the XML/JSON result and Unity logs.
- Use `unity command ... eval --code` for live scene inspection. Return plain numeric DTOs for vectors; Unity object graphs can create JSON self-reference errors.
- Build a development target first, exercise runtime commands, then build a clean release with runtime automation disabled. Record editor, CLI, package, and asset versions in the project README.
- Do not use unrelated Cloud/VCS provisioning, Android signing, proxy, or custom-template publishing surfaces unless the user explicitly expands scope.
