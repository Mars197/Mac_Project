# Mac_Project 全局工作区

`Mac_Project` 是这台 Mac 的全局控制仓库，用来管理本机 Agent/开发环境的结构、文档、运行手册和项目索引。

它不作为具体产品代码仓库使用。具体项目必须放在 `projects/` 下，并各自拥有独立 git 仓库。

## 目录约定

```text
Mac_Project/
├─ docs/          # 全局规划、架构、路线图
├─ inventory/     # 服务清单和账号状态，只放脱敏信息
├─ runbooks/      # 本机操作手册和排障步骤
├─ templates/     # 新项目模板
├─ scripts/       # 全局自动化脚本
├─ hermes/        # Hermes 可见配置入口，home/ 不进 git
├─ projects/      # 独立项目仓库，每个项目自己 git init
└─ archives/      # 迁移归档和旧仓库元数据，git/ 不进 git
```

## 全局和局部边界

全局仓库负责：

- 记录本机接入了哪些服务，例如 GitHub、Gitee、飞书、微信、Hermes。
- 保存脱敏后的运行手册、服务状态、项目索引。
- 保存 launchd、SSH、Hermes 等可见配置入口。
- 保存跨项目规划文档。

局部项目仓库负责：

- 产品或框架代码。
- 项目自己的测试、文档、发布配置。
- 项目自己的 `.agentops/` 运行状态，但该目录必须忽略。

## 安全规则

- 不提交 token、API key、OAuth session、cookie。
- 不提交 `hermes/home/`。
- 不提交 `.agentops/`。
- 不提交 `archives/git/` 里的旧仓库元数据。
- `projects/*/` 是独立仓库，外层全局仓库不追踪其内部源码。

## 新建项目

在全局工作区中新建项目时，使用：

```bash
scripts/new-project.sh project-name "项目说明"
```

示例：

```bash
scripts/new-project.sh ai-crm "AI CRM 实验项目"
```

脚本会：

- 在 `projects/project-name/` 创建项目
- 套用 `templates/project-default/`
- 生成项目级 `AGENTS.md`
- 初始化独立 git 仓库
- 写入初始提交
- 更新 `projects/README.md`

## 文档分层

- 临时讨论、未确认草稿：`scratch/`，不进 git
- 临时收集箱：`inbox/`，不进 git
- 全局正式文档：`docs/`
- 项目正式文档：`projects/<project>/docs/`
- 项目级临时草稿：`projects/<project>/scratch/`，不进 git

## 当前重点项目

- `projects/local-agentops`：本地优先 AgentOps 框架。
