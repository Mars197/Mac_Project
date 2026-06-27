# 项目模板

`templates/` 保存全局项目模板。新建项目时应通过脚本复制模板，而不是手工拼目录。

## 默认模板

```text
templates/project-default/
```

用于生成本地优先、中文文档优先、Agent 友好的独立项目仓库。

## 使用方式

```bash
scripts/new-project.sh ai-crm "AI CRM 实验项目"
```

生成结果：

```text
projects/ai-crm/
├─ .git/
├─ AGENTS.md
├─ README.md
├─ .gitignore
├─ docs/
├─ design/
├─ scratch/
└─ .agentops/
```
