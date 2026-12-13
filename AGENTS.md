# POSPilot

## Project purpose

POSPilot is a Windows desktop tool for diagnosing and maintaining POS checkout
computers used by service centers (ЦТО). The intended workflow is to help a
technician inspect the PC, Windows services, cash-register software, drivers,
connected equipment, integrations and overall system health.

The current codebase is a Rust Windows task manager and resource governor.
POS-specific diagnostics are the product direction; do not describe a check as
implemented until it exists in the code.

## Architecture

- `pospilot-sys`: safe wrappers around Win32 and NT APIs; this is the only crate
  allowed to contain `unsafe` code.
- `pospilot-core`: Windows process inspection, sampling, controls and inventory.
- `pospilot-policy`: settings, rules, policy decisions and history analysis.
- `pospilot-ipc`: local named-pipe protocol and client.
- `pospilot-service`: Windows background service and privileged operations.
- `pospilot-ai`: per-user AI settings, request construction and adapters.
- `pospilot-gui`: egui desktop application.
- `pospilot-cli`: command-line tools and local stdio MCP server.

The main app icon source is `assets/pospilot-app-icon.png`. The GUI resizes it
for the window and tray; `assets/pospilot.ico` is embedded in Windows binaries
and used by the installer. `assets/pospilot-logo.png` is the README wordmark.

## Working rules

- Read `CLAUDE.md` before changing code. Its Windows resource-safety rule is
  mandatory.
- Write code and code comments in English.
- Keep changes small, direct and easy to understand. Prefer one clear source of
  truth and explicit errors over hidden fallback behavior.
- Keep memory, handles, threads, address space and kernel resource use bounded.
  Test failure paths through injected seams; never cause real resource
  exhaustion on the developer's Windows machine.
- Work on the existing `main` branch. Do not create branches or worktrees unless
  the user asks.
- Run relevant checks after each change and commit each completed step. Write
  commit messages in concise Russian with an emoji.

## Project documentation

- `README.md`: product overview, development commands and architecture summary.
- `docs/visual-design.md`: desktop visual conventions.
- `docs/localization.md`: supported languages and localization workflow.
- `docs/repository-migration.md`: migration from the original RustWTM identity.
- Put detailed operational runbooks in `docs/runbooks/` when they are needed.
