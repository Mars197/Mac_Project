# Hermes 运行手册

## 关键路径

- Hermes 可见入口：`/Users/apple/Desktop/Mac_Project/hermes`
- Hermes runtime home：`/Users/apple/Desktop/Mac_Project/hermes/home`
- 兼容链接：`~/.hermes -> /Users/apple/Desktop/Mac_Project/hermes/home`
- launchd plist：`/Users/apple/Library/LaunchAgents/ai.hermes.gateway.plist`
- launchd 启动脚本副本：`~/Library/Application Support/Hermes/run-gateway.sh`
- launchd stdout/stderr：`~/Library/Logs/Hermes/`

## 常用检查

```bash
HERMES_HOME=/Users/apple/Desktop/Mac_Project/hermes/home hermes status
launchctl print gui/$(id -u)/ai.hermes.gateway
pgrep -afil 'hermes_cli.main gateway run|run-gateway.sh'
```

## 重启 Gateway

```bash
launchctl kickstart -k gui/$(id -u)/ai.hermes.gateway
```

## 安全注意

- 不要提交 `hermes/home/`。
- 不要把 `.env`、OAuth、session、数据库、日志上传到远端仓库。
- 用户可见报告中不要展示一次性 websocket URL、token、cookie 或 API key。
