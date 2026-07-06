# Projects 项目区

这里存放独立项目仓库。每个项目必须自己 `git init`，外层 `Mac_Project` 不追踪项目内部源码。

## 当前项目

- `local-agentops`：本地优先 AgentOps 框架。
- `xiaoweiba-wenwen`：小尾巴问问：宠物智能问答微信小程序 MVP

## 规则

- 新项目统一放在 `projects/<project-name>/`。
- 每个项目有自己的 README、测试、文档和 release 规则。
- 每个项目的 `.agentops/`、`.env`、日志、缓存必须忽略。
- 新项目应通过 `scripts/new-project.sh <project-name> "项目说明"` 创建。
- 外层 `Mac_Project` 不追踪项目内部源码。

## 新建项目示例

```bash
scripts/new-project.sh ai-crm "AI CRM 实验项目"
```
