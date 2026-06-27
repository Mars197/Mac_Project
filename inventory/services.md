# 服务清单

本文件只记录脱敏状态，不记录任何 token、secret、cookie 或一次性连接参数。

## 已接入

| 服务 | 状态 | 说明 |
| --- | --- | --- |
| GitHub | 已接入 | SSH 已认证，Hermes MCP 已启用 |
| Gitee | 已接入 | SSH 已认证，API token 已配置到 Hermes |
| DeepSeek | 已接入 | Hermes 主模型使用 `deepseek-v4-pro` |
| Hermes Gateway | 运行中 | launchd 管理，连接飞书和微信 |
| 飞书 | 已接入 | Hermes Gateway websocket 模式 |
| 微信 | 已接入 | Hermes Gateway 个人微信通道 |

## 待接入候选

| 服务 | 状态 | 说明 |
| --- | --- | --- |
| Discord | 未接入 | 后续按需接入 |
| 手机远程控制 | 未接入 | 待选方案 |
| Team/Cloud 控制平面 | 未接入 | AgentOps 框架后续能力 |
