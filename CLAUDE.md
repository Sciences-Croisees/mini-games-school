# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Godot 4.6 project (`config/name="2026-godot-gdscript-template"`) using Forward Plus rendering and Jolt Physics for 3D. It is structured as a reusable manager-based template/scaffold rather than a single finished game — expect scenes and managers to be added/removed as new mini-games or systems are built on top of it.

## Development

- Open the project folder in Godot 4.6 and press F5, or open directly to the main scene (`scenes/main.tscn`, set via `run/main_scene` in `project.godot`).
- There are no `.gd` unit tests — verification is done by running the project in the Godot editor. CI lives in `.github/workflows/`: `gdstyle.yml` lints the `.gd` files changed by each PR, `build-deploy.yml` exports all platforms and publishes to itch.io when a PR is merged into `develop`.
- Input actions (`action_forward`, `action_backward`, `action_turn_left`, `action_turn_right`) are defined in `project.godot` under `[input]`, not hardcoded — check there before adding new input handling.

## Architecture

The project uses a **manager pattern**: a central `GameManager` owns a list of `Manager` subclasses, initializes them in order, and exposes shared `GameState`/`GameData` to all of them.

- **GameManager** (`scripts/managers/game_managers.gd`): lives under `Global/GameManager` in `scenes/main.tscn`. On `initialize()` (called from `Main._ready()`), it builds a fresh `GameState` from its exported `GameData` resource, then calls `initialize(self)` on every manager in its `managers` getter, in order, and finally emits `initialized`. **New managers must be added to both the `@export_category("Managers")` block and the `managers` getter array**, or they will never be initialized despite being wired in the scene tree.
- **Manager** (`scripts/managers/manager.gd`): `@abstract` base class. Exposes `game_state` and `game_data` as computed properties that proxy to the owning `GameManager`. Subclasses override `initialize(game_manager)` and must call `super.initialize(game_manager)` first.
- **GameUIManager** (`scripts/managers/game_ui_manager.gd`): instantiates the `game_ui_prefab` PackedScene, calls `initialize()` on it, and reparents it under `root_scene` (wired to the scene root via NodePath, not hardcoded).
- **GameState** (`scripts/state/game_state.gd`): `extends Object`, constructed fresh each run in `GameManager.initialize()` from a `GameData` argument. Add mutable runtime state here (see the `CharacterState`-style pattern below for signals).
- **GameData** (`scripts/data/game_data.gd`): `extends Resource`, stored as `data/game_data.tres` and exported on `GameManager`. Holds static/tunable config (e.g. `linear_speed`, `rotation_speed`) editable in the Inspector without touching code. Each school year is a `SchoolYearData` exported in its own field, grouped by `@export_category` (`primary_1`…`primary_6`, `secondary_1`…`secondary_6`, `quadrimester_1`…`quadrimester_6`); the `study_levels` getter assembles them into runtime `StudyLevelData` objects (Primaire, Secondaire, Supérieur), so new study levels or years are added there. Content hierarchy: `study_levels` (`StudyLevelData`, e.g. Secondaire) → `school_years` (`SchoolYearData`, e.g. S4) → `subjects` (`SubjectData`, e.g. Biologie) → `levels` (`LevelData`) → `mini_games`. `GameState` tracks the current/unlocked level per (study level, school year, subject) triple; use `GameData.levels_of(study_level_index, school_year_index, subject_index)` to get a subject's levels. The school year menu is skipped when a study level has exactly one school year.
- **Main** (`scripts/main.gd`): root node of `scenes/main.tscn`; its only job is calling `game_manager.initialize()` in `_ready()`.

### Scene structure (`scenes/main.tscn`)

- `Global`: singleton-style nodes — `GameManager` (and its child managers, e.g. `GameUIManager`) plus `Camera3D`.
- `Level`: container for gameplay entities (currently empty at the scene root level; per-level content is expected to live here).
- `Environment`: `WorldEnvironment` with sky/tonemap/glow config.
- `Lighting`: `DirectionalLight3D` with shadows enabled.

### Resource layout

- `content/prefabs/`: instantiable scenes (e.g. `box.tscn`, `ui/game_ui.tscn`, `ui/button_level_ui.tscn`), referenced by managers via `@export`ed `PackedScene`.
- `content/theme/`: shared `Theme` resource and `StyleBoxFlat` variants used by UI prefabs.
- `content/materials/`, `content/models_3d/`: 3D assets (materials, `.glb` models + textures).
- `data/`: `GameData` `.tres` instances.
- `scripts/`: mirrors the conceptual layers — `managers/`, `state/`, `data/`, `ui/`.
- `scripts/mini_games/`: one folder per mini-game (`crossword/`, `memo/`, `crypto/`) holding that game's runtime logic and `Resource` data classes; `mini_game_data.gd` (the shared `MiniGameData` base) sits at the folder root. The matching `*_ui.gd` scripts live in `scripts/ui/` with the rest of the UI scripts.
- Crossword grids are generated in the editor, not at runtime: each `WordData` stores its `grid_position` and `is_horizontal`, written by `CrosswordGenerator.regenerate()` from the "Crossword" main-screen plugin (`addons/crossword/`) or the CSV importer. `CrosswordUI` only reads them via `CrosswordData.build_placements()`. Scripts used by the plugin (crossword data, generator, placement, `MiniGameData`) are `@tool`.

## Key conventions

- All managers extend `Manager` and implement `initialize(game_manager)`, calling `super.initialize(game_manager)` first.
- UI scenes live in `content/prefabs/ui/`; their scripts extend `Control` and expose an `initialize(game_manager)` entry point, called by the manager that instantiates them (see `GameUI.initialize` in `scripts/ui/game_ui.gd`).
- Scene organization follows the fixed top-level grouping: `Global` (singletons/managers), `Level` (gameplay), `Environment` (rendering), `Lighting` (lights).
- GDScript uses PascalCase for `class_name` declarations.
- **No `LineEdit` for gameplay text input** — mini-games read letters from the in-game `VirtualKeyboardUI` (`content/prefabs/ui/virtual_keyboard.tscn`, AZERTY, signals `letter_pressed`/`erase_pressed`; it also forwards physical keyboard input). The Android system keyboard is unreliable (dismissal, autocorrect, missing backspace events). Answers are compared accent-insensitively via `LetterNormalizer` (typing `E` matches `É`), and only letters `LetterNormalizer.is_typeable` can be hidden.
- **GDScript style is enforced by gdstyle** (official Godot style guide) — rules live in `gdstyle.toml`; naming/format/order rules are errors, quality rules are warnings. The `gdstyle` PR check lints only the `.gd` files changed by the PR, so any touched file must pass `gdstyle fmt --check` and `gdstyle check` as a whole. The editor plugin (`addons/gdstyle/`) runs in CLI mode (no GDExtension, to keep Android/Web exports clean).
- **Editor addons are never exported** — each editor-only addon is listed in the `exclude_filter` of every export preset (`addons/<name>/*`), and game code must never reference it. Runtime addons are exported normally. To add an editor addon, follow the README section *Ajouter un addon*.
- **No comments in code** — never write comments in GDScript files. Names should be self-explanatory; if a comment feels necessary, rename the function/variable instead.
- **Exports are always assigned** — `@export` variables are wired in the Godot Inspector and guaranteed to be set at runtime. Never add `if x == null` guards or null checks on exported variables.
- When adding a manager, wiring it only into the scene tree is not enough — it must also be added to `GameManager`'s exported vars and its `managers` getter array (see Architecture above), or `initialize()` will silently skip it.
