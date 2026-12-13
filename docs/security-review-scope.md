# POSPilot security review scope

| Boundary | Source entry points | Review focus |
|---|---|---|
| Local user to LocalSystem | [Service IPC](../crates/pospilot-service/src/ipc_server.rs), [client](../crates/pospilot-ipc/src/lib.rs), [pipe primitives](../crates/pospilot-sys/src/pipe.rs) | Installed-service identity, pipe ACL, client impersonation, admin and session checks, frame limits, shutdown and worker accounting |
| LocalSystem to processes or services | [Engine](../crates/pospilot-service/src/engine.rs), [executor](../crates/pospilot-service/src/executor.rs), [process controls](../crates/pospilot-core/src/control.rs) | PID and creation-time pairing, protected targets, rollback ownership, failure paths |
| Telegram to LocalSystem | [Bot](../crates/pospilot-service/src/telegram.rs), [settings](../crates/pospilot-policy/src/telegram.rs) | Production build profile, local opt-in, allowlists, private chats, confirmation lifetime, persisted token and outbound diagnostics |
| Device helper to hardware | [Service provider](../crates/pospilot-service/src/hardware.rs), [helper](../hardware/PosPilot.Hardware/), [hardware setup](hardware.md) | Provider path, capability and staleness checks, lease expiry, restoration and driver compatibility |
| Machine-wide settings and installation | [Task Manager](../crates/pospilot-core/src/task_manager.rs), [program blocker](../crates/pospilot-service/src/blocker.rs), [firewall](../crates/pospilot-sys/src/firewall.rs), [installer](../installer/POSPilot.wxs) | Protected paths, ownership and removal of IFEO/firewall entries, upgrades and repair |
| User-session diagnostics and integrations | [CLI MCP](../crates/pospilot-cli/src/mcp.rs), [AI adapters](../crates/pospilot-ai/), [Docker monitor](docker.md) | Caller rights, data sent outside the machine, credential handling and service independence |

Record the exact source revision, Cargo features, Windows build, service
account and any installed helper or driver. Machine-wide changes and physical
device writes need an isolated test environment. Use injected failures for
resource-failure paths. See the [repository rules](../CLAUDE.md).
