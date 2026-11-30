# Project Rules: Godot 4 Solo Game

## Tech Stack & Architecture
- Engine: Godot 4.x (GDScript with strict static typing; C# only where explicitly requested).
- Architecture: Composition over deep inheritance. Prefer small component nodes, custom `Resource` classes for data/stats, and node-based Finite State Machines (FSM) for entities.
- Communication: "Signal up, call down" — child nodes emit signals, parent nodes call methods on direct children. Avoid `get_node("../../...")` fragile paths.

## Coding Standards (GDScript)
- Always use explicit static types for variables, function parameters, and return types (`var speed: float = 5.0`, `func take_damage(amount: int) -> void:`).
- Order of declarations in every script:
  1. `class_name` / `extends`
  2. `signals`
  3. `enums` and `const`
  4. `@export` variables (grouped with `@export_group`)
  5. Public and private (`_prefix`) variables
  6. `@onready` variables
  7. Built-in virtual methods (`_ready`, `_physics_process`, `_unhandled_input`)
  8. Public methods, then private methods
- Use `snake_case` for variables, functions, and file names; `PascalCase` for `class_name` and nodes.

## Hard Constraints for AI Agent
- NEVER edit `.tscn` or `.tres` scene/resource files directly unless explicitly asked. Write/update scripts (`.gd`) and explain what nodes or signals to connect in the Godot Inspector.
- Keep diffs minimal and focused on the requested task. Do not rewrite unrelated working systems.
- Before adding a new system, check existing scripts in `res://` to reuse current signals, resources, or state classes.
