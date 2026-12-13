<p align="center">
  <img src="assets/pospilot-logo.png" width="360" alt="POSPilot logo">
</p>

<h1 align="center">POSPilot</h1>

A Windows diagnostics workbench for service-center technicians who maintain
POS checkout computers. POSPilot is designed to help inspect the full
workstation: Windows, POS software, connected cash registers and peripherals,
drivers, services and integrations.

The current Rust app builds on a Windows task manager and resource governor.
It provides the system monitoring and management features listed below;
POS-specific checks for cash-register software, devices and integrations are
still being developed.

[Website](https://github.com/Lairon1/POSPilot) · [Downloads](https://github.com/Lairon1/POSPilot/releases/latest) ·
[Changelog](CHANGELOG.md) · [Issues](https://github.com/Lairon1/POSPilot/issues)

[![CI](https://github.com/Lairon1/POSPilot/actions/workflows/ci.yml/badge.svg)](https://github.com/Lairon1/POSPilot/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/Lairon1/POSPilot)](https://github.com/Lairon1/POSPilot/releases/latest)

![POSPilot Performance view with CPU, memory, GPU, disk and network graphs](screenshots/performance.png)

[Process workspace](screenshots/processes.png) · [Compact layout](screenshots/processes-compact.png) ·
[More screenshots](docs/screenshots.md)

## Install

POSPilot supports 64-bit Windows 10 1809 or later and Windows 11. Download the versioned
MSI from [GitHub Releases](https://github.com/Lairon1/POSPilot/releases/latest).
The MSI requests administrator approval, installs to `C:\Program Files\POSPilot`,
and starts the governor service. To run the app without installing a service,
extract the release ZIP and open `pospilot.exe`.

[Verify a download, use the install script, or uninstall](docs/installation.md).

## Current capabilities

- **Inspect processes.** Switch between a list, tree and app groups. Inspect
  threads, handles, modules, memory maps, hosted services and wait chains.
  [Process workspace](docs/process-workspace.md) · [Inspection guide](docs/process-inspection.md)
- **Diagnose usage.** Follow CPU, memory, GPU, disk and network activity,
  inspect historical samples, and see which processes own listening ports.
  [Performance timeline](docs/performance-timeline.md) · [Sampling and limits](docs/performance-resources.md)
- **Protect responsiveness.** Preview CPU throttling, per-app budgets, rules
  and optional working-set trimming before enabling enforcement.
  [Configuration](docs/configuration.md) · [Memory Guard measurements](docs/memory-guard.md)
- **Place apps on cores.** Keep an app on chosen cores, keep apps apart
  while they run together, or reserve cores for one app.
  [Core placement](docs/core-placement.md)
- **Power while an app runs.** Switch to a power plan and keep the computer
  awake while a render or a call runs; the previous plan comes back after.
  [App power](docs/app-power.md)
- **Manage Windows and local workloads.** Review startup entries, services,
  installed apps and packages, inspect disk usage and monitor local Docker
  containers. [Installed apps](docs/inventory-app-management.md) · [Docker](docs/docker.md)
- **Monitor hardware.** Read temperatures, power, fan RPM and clocks where the
  provider supports them. Compatible devices can use opt-in fan curves.
  [Hardware setup and validation](docs/hardware.md) · [CPU controls](docs/cpu-controls.md)
- **Use optional tools.** The Telegram bot reports from allowed chats. The CLI
  also provides a local MCP server and per-user AI providers for reviewed
  diagnostic requests. [Telegram](docs/telegram.md) · [CLI, MCP and AI](docs/usage.md#cli)

## Get started

Open **POSPilot** from the Start Menu. Right-click a process to see available
actions. Review **Events** before turning on automation in **Settings**.
The optional [Ctrl+Shift+Esc integration](docs/task-manager.md) lets an
administrator choose POSPilot as the Windows Task Manager entry point.

```powershell
pospilot-cli list --sort mem -n 20
pospilot-cli ports --known
pospilot-cli sensors --json
pospilot-cli config show
```

The service reads `%ProgramData%\POSPilot\config.toml`. Save changes from an
elevated app or validate and apply them with `pospilot-cli config check` and
`pospilot-cli config apply`. [Configuration reference](docs/configuration.md)

## Architecture

| Crate | Purpose |
|---|---|
| `pospilot-sys` | Safe Win32 and NT API wrappers, the workspace's only `unsafe` crate |
| `pospilot-core` | Windows sampling, inspection, process controls and inventory |
| `pospilot-policy` | Policy decisions, rule evaluation, settings and historical analysis |
| `pospilot-ipc` | Local named-pipe protocol and client |
| `pospilot-service` | Windows governor, executor, history and privileged request handlers |
| `pospilot-ai` | Per-user AI provider settings, request construction and adapters |
| `pospilot-gui` | egui desktop app (`pospilot.exe`) |
| `pospilot-cli` | CLI and local stdio MCP server (`pospilot-cli.exe`) |

The service runs as LocalSystem. Local pipe control requests require an
elevated administrator and process detail queries run with the caller's
rights. [Security policy and privilege boundaries](SECURITY.md)

## Development

```powershell
cargo build --locked --workspace
cargo fmt --all -- --check
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
```

The toolchain is pinned in `rust-toolchain.toml`. For the optional hardware
helper, see the [build instructions](docs/hardware.md).

[Contributing](CONTRIBUTING.md) · [Roadmap](docs/product-roadmap.md) ·
[Release notes and reviews](CHANGELOG.md) · [Display settings](docs/display-preferences.md) ·
[Language support](docs/localization.md)

## License

[MIT](LICENSE). Maintained by [OXOGNET OÜ](https://oxog.net), Estonia.
See [MAINTAINERS.md](MAINTAINERS.md) for contact details.
