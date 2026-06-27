# 工作区隔离设计

## 定位

`Mac_Project` 是全局工作区，负责记录本机 AgentOps 环境的组织方式。具体产品或框架必须放入 `projects/` 下的独立仓库。

## 边界

### 全局仓库

全局仓库保存：

- 脱敏后的服务清单
- 运行手册
- 架构计划
- 项目索引
- Hermes、launchd、SSH 等可见配置入口

全局仓库不保存：

- 具体产品源码
- token、API key、OAuth session
- `hermes/home/`
- `.agentops/`
- 子项目内部源码

### 局部仓库

局部仓库保存：

- 产品源码
- 项目级文档
- 测试和 CI 配置
- 发布配置

局部仓库不保存：

- `.agentops/` runtime
- `.env`
- 日志、缓存、数据库

## 当前布局

```text
Mac_Project/
├─ docs/
├─ inventory/
├─ runbooks/
├─ hermes/
├─ projects/
│  └─ local-agentops/
└─ archives/
   └─ git/
```

旧的 `Mac_Project` git 元数据已归档到 `archives/git/`，用于必要时回退。
