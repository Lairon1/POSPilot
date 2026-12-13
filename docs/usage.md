# GUI, CLI and service usage

## GUI

Start **POSPilot** from the Start Menu. Right-click a process for actions.
The badge in the top-right corner shows whether the GUI is connected to the
service; run it as administrator to send commands through the service.

## CLI

```text
pospilot-cli list --sort mem -n 20          one-shot listing
pospilot-cli list --json                    the same as JSON (also `info`, `ports`)
pospilot-cli sensors --json                local read-only hardware readings
pospilot-cli cores                         logical processors and relative P/E tiers
pospilot-cli affinity 1234 --ecores         use the regular efficient tier
pospilot-cli power show                    shared Windows frequency policy (read-only)
pospilot-cli top                            live view (c/m/d/p/n to sort, q to quit)
pospilot-cli info chrome                    details of every chrome.exe
pospilot-cli kill 1234 --tree               end a process and its descendants
pospilot-cli suspend notepad / pospilot-cli resume notepad
pospilot-cli trim chrome                    trim the working sets of chrome.exe processes
pospilot-cli dump 1234                      full memory dump file, for debugging
pospilot-cli priority 1234 below-normal
pospilot-cli affinity 1234 0-3,6
pospilot-cli eco 1234 on
pospilot-cli limit 1234 --cpu 10 --memory 2G   hard caps (Ctrl+C lifts them)
pospilot-cli history --hours 24             long-term per-app usage and findings
pospilot-cli app-limit set node.exe --cores 2 --memory 8G   persistent app budget
pospilot-cli app-limit list                 configured app limits and their usage
pospilot-cli ports --known                  listening ports of dev tools and servers
pospilot-cli free-port 3000 --yes           end whatever keeps port 3000 busy
pospilot-cli config show                    the service's configuration
pospilot-cli config check my.toml           validate a file
pospilot-cli config apply my.toml           validate and apply it (elevated)
pospilot-cli mcp [--allow-control]          MCP server for AI assistants (stdio)
pospilot-cli ai setup --provider anthropic  choose an AI provider (and agree to send facts)
pospilot-cli ai key                         store its API key (typed hidden, or piped)
pospilot-cli ai models / pospilot-cli ai test        list models, check the key
pospilot-cli ai explain chrome              what is it, is it safe, should I end it?
pospilot-cli ai advise "why is my fan loud?"   advice about the whole PC
pospilot-cli ai explain 1234 --dry-run      print what would be sent, send nothing
pospilot-cli ai setup --provider anthropic --lookups off   answer only from the facts sent
```

`pospilot-cli ai` and the window share `%APPDATA%\POSPilot\ai.toml`. Providers:
`anthropic`, `openai`, `gemini`, `openrouter`, `groq`, `deepseek`, `mistral`,
`xai`, `ollama`, `lmstudio` and `custom` (any OpenAI-compatible `--base-url`).
The key can also come from `POSPILOT_AI_KEY` or the provider's own variable
(`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`, `GEMINI_API_KEY`, …). Requests go from
your session with your key, never from the service; keys travel only over
HTTPS (or to this PC), and redirects are refused so a key never reaches
another host.

To let an MCP client use it, add POSPilot to its server list, e.g. in Claude
Desktop's `claude_desktop_config.json`:

```json
{ "mcpServers": { "pospilot": { "command": "C:\\Program Files\\POSPilot\\pospilot-cli.exe", "args": ["mcp"] } } }
```

or with Claude Code: `claude mcp add pospilot -- "C:\Program Files\POSPilot\pospilot-cli.exe" mcp`.
Tools: `system_overview`, `list_processes`, `process_details`,
`process_report` (usage, path, signature, parent and children, hosted services,
ports, startup entries in one call), `process_tree`, `process_modules`,
`why_not_responding`, `why_wont_it_end`, `network_connections`, `services`,
`startup_items`, `app_history`, `drives`, `recent_events`; prompts
`explain_process`, `diagnose_slowdown` and `security_review`; with
`--allow-control` also `end_process`, `suspend_process`,
`resume_process`, `set_priority` and `efficiency_mode`, which require the
`create_time` that `list_processes` reports, so a PID reused meanwhile is
refused.

Targets are PIDs or image names (`.exe` optional, case-insensitive).

## Service

```text
pospilot-service install | uninstall | start | stop
pospilot-service cleanup                remove POSPilot's program blocks and firewall rules
pospilot-service console --data-dir .\data    run the engine in the foreground
```

The service runs as SYSTEM, so `install` refuses a folder that others than
administrators can change (or that a folder above lets them move): install
from Program Files with the [MSI or reviewed install script](installation.md). To install a development
build from its build folder, set `POSPILOT_ALLOW_ANY_INSTALL_DIR=1` first, on
a development machine only.
