# Mac_Project 全局 Agent 规则

本文件用于让 Codex/Agent 在任何新窗口中理解 `Mac_Project` 的全局工作区约定。

## 工作区定位

`/Users/apple/Desktop/Mac_Project` 是全局控制仓库，只管理本机 Agent 开发环境、服务清单、运行手册、项目索引和跨项目文档。

具体产品或框架代码必须放在 `projects/<project-name>/`，并作为独立 git 仓库管理。

## 文档路由

当用户要求输出文档时，先判断“临时/正式”，再判断“全局/项目”。

### 全局文档

- 临时想法、未确认讨论、草稿、效果探索：放到 `scratch/YYYY-MM-DD-topic/`
- 外部资料临时收集：放到 `inbox/YYYY-MM-DD-topic/`
- 全局架构、路线图、服务治理：放到 `docs/`
- 全局运行手册：放到 `runbooks/`
- 全局服务状态：放到 `inventory/`

### 项目文档

如果用户提到具体项目，例如 `local-agentops`，优先进入 `projects/local-agentops/` 并遵守该项目的 `AGENTS.md`。

默认项目内路由：

- 临时需求、草稿、讨论过程：`scratch/YYYY-MM-DD-topic/`
- 正式需求：`docs/requirements/YYYY-MM-DD-topic.md`
- 正式方案/spec：`docs/specs/YYYY-MM-DD-topic.md`
- 执行计划：`docs/plans/YYYY-MM-DD-topic.md`
- 架构决策：`docs/adr/YYYY-MM-DD-topic.md`
- 架构图/Mermaid：`docs/architecture/`
- 最终报告/复盘：`docs/reports/`
- 效果图、样式稿、视觉草案：`design/mockups/`
- 架构图源文件：`design/diagrams/`

如果用户没有说明临时还是正式，默认放入 `scratch/`，不要直接写入正式 `docs/`。

## 新建项目规则

当用户在全局工作区要求“新建 xxx 项目”时：

1. 使用 `scripts/new-project.sh <project-name> "<description>"` 创建项目。
2. 项目必须创建在 `projects/<project-name>/`。
3. 项目必须套用 `templates/project-default/`。
4. 项目必须初始化独立 git 仓库。
5. 项目必须包含项目级 `AGENTS.md`、`README.md`、`.gitignore`、`docs/`、`design/`、`scratch/`。
6. 更新 `projects/README.md` 项目索引。
7. 外层 `Mac_Project` 不追踪子项目内部源码。

项目名必须使用小写 kebab-case，例如 `local-agentops`、`ai-crm`。

## 安全规则

- 不提交 token、API key、OAuth session、cookie。
- 不提交 `hermes/home/`。
- 不提交 `.agentops/`。
- 不提交 `scratch/`、`inbox/`、`tmp/`、`drafts/`。
- 不提交 `archives/git/`。
- 用户可见报告中不得展示密钥、cookie、一次性连接 URL。

## 执行前检查

进行文件写入前，先确认当前目录属于：

- 全局仓库：`/Users/apple/Desktop/Mac_Project`
- 或项目仓库：`/Users/apple/Desktop/Mac_Project/projects/<project-name>`

写完后必须运行：

```bash
git status --short --ignored=matching
```

确认没有把 runtime、密钥、临时草稿或子仓库源码加入错误仓库。
