# 新建项目运行手册

## 目标

用统一模板创建干净的独立项目仓库，确保每个项目天然带有文档路由、Agent 规则、忽略规则和初始 git 历史。

## 命令

在 `Mac_Project` 根目录运行：

```bash
scripts/new-project.sh project-name "项目说明"
```

项目名必须是小写 kebab-case，例如：

```bash
scripts/new-project.sh ai-crm "AI CRM 实验项目"
```

## 生成内容

```text
projects/project-name/
├─ .git/
├─ AGENTS.md
├─ README.md
├─ .gitignore
├─ docs/
├─ design/
├─ scratch/
└─ .agentops/
```

## 规则

- `docs/` 和 `design/` 是正式资产，可以进 git。
- `scratch/` 是临时草稿，不进 git。
- `.agentops/` 是运行状态，不进 git。
- `.env`、日志、缓存、数据库不进 git。
- 外层 `Mac_Project` 只更新项目索引，不追踪子项目源码。

## 验证

创建后检查：

```bash
git -C projects/project-name status --short --ignored=matching
git status --short --ignored=matching
```

预期：

- 子项目仓库状态干净。
- 外层仓库只显示 `projects/README.md` 有更新。
- 外层仓库忽略 `projects/project-name/`。
