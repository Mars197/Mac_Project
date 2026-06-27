# Hermes Workspace

Hermes has been moved into this repository for visibility in Finder.

## Paths

- Runtime home: `hermes/home`
- Source checkout: `hermes/home/hermes-agent`
- Main config: `hermes/home/config.yaml`
- Secrets env: `hermes/home/.env`
- Gateway app logs: `hermes/home/logs/gateway.log`
- launchd stdout/stderr logs: `~/Library/Logs/Hermes/gateway.log`
- launchd service plist: `hermes/launchd/ai.hermes.gateway.plist`
- launchd executable copy: `~/Library/Application Support/Hermes/run-gateway.sh`
- SSH host config: `hermes/ssh/config`

## Compatibility Links

The original locations are kept as symlinks so existing tools still work:

- `~/.hermes` -> `Mac_Project/hermes/home`
- `~/.ssh/config` -> `Mac_Project/hermes/ssh/config`
- `~/Library/LaunchAgents/ai.hermes.gateway.plist` is hard-linked to
  `Mac_Project/hermes/launchd/ai.hermes.gateway.plist`

The launchd executable and stdout/stderr log paths live under `~/Library`
because macOS blocks background launch agents from spawning scripts and
opening standard logs directly under `Desktop`.

## Safety

`hermes/home/` is intentionally ignored by git. It contains API keys,
OAuth tokens, session state, logs, databases, virtual environments, and
other machine-local runtime data. Do not force-add it.

Private SSH keys remain in `~/.ssh` and were not moved into the repository.

Useful checks:

```bash
hermes status
hermes gateway status
tail -f hermes/home/logs/gateway.log
tail -f ~/Library/Logs/Hermes/gateway.log
```
