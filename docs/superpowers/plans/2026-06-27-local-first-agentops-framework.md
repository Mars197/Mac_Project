# 本地优先 AgentOps 框架实施计划

> **给执行 Agent 的要求：** 实施本计划时必须使用 `superpowers:subagent-driven-development`（推荐）或 `superpowers:executing-plans`，并按任务逐项推进。所有步骤使用 checkbox（`- [ ]`）追踪状态。

**目标：** 构建一个本地优先的 AgentOps 框架，支持项目初始化、通过适配器运行 Agent 任务、记录事件、执行验收、生成追踪（trace）报告，并能从检查点（checkpoint）恢复。

**架构：** MVP 采用 Python CLI + 小型运行内核。内核围绕事件溯源、可插拔运行时适配器（Runtime Adapter）、模型网关、工具注册表、验收关卡、checkpoint 恢复和本地 HTML trace 报告构建。Hermes 是第一个 Runtime Adapter，不是框架内核本身。

**技术栈：** Python 3.11、Typer、Pydantic、SQLite、JSONL、Jinja2、pytest、ruff、mypy、Hermes CLI、OpenAI-compatible HTTP APIs。

---

## 范围

### MVP 包含

- 本地 CLI 命令：`agentops init`、`agentops run`、`agentops trace`、`agentops report`、`agentops resume`、`agentops doctor`
- 项目本地状态目录：`.agentops/`
- Event Store：JSONL 追加写事件 + SQLite 查询索引
- State Store：保存 run、step、checkpoint、artifact、status
- Runtime Adapter 接口： `start()`, `send_task()`, `stream_events()`, `pause()`, `resume()`, `cancel()`, `snapshot()`, `restore()`
- HermesAdapter：调用本机已有 Hermes 安装，路径为 `/Users/apple/Desktop/Mac_Project/hermes/home`
- Model Gateway：支持 OpenAI-compatible provider 和 DeepSeek 配置
- Tool Registry：工具必须注册权限、风险等级、超时、重试、沙箱和审计元数据
- Acceptance：确定性命令、LLM judge、风险摘要、人工接管标记
- Trace Report：本地 HTML 报告，展示时间线、模型调用、工具调用、测试、产物、成本和最终验收
- Recovery Engine：checkpoint、resume、git diff 快照、artifact 快照、run 状态恢复
- 中文优先的注释和说明文档

### MVP 暂不包含

- 带登录的 Web Console
- 团队 RBAC
- 云端服务器
- 插件市场 UI
- 分布式 worker
- 高可用部署
- 企业 SSO
- git 管理范围之外的全文件系统回滚

这些是后续架构扩展点，不是第一版实现要求。

---

## 仓库结构

创建或修改以下文件：

```text
/Users/apple/Desktop/Mac_Project/
├─ pyproject.toml
├─ README.md
├─ .gitignore
├─ src/local_agentops/
│  ├─ __init__.py
│  ├─ cli.py
│  ├─ config.py
│  ├─ paths.py
│  ├─ ids.py
│  ├─ events/
│  │  ├─ __init__.py
│  │  ├─ schema.py
│  │  └─ store.py
│  ├─ state/
│  │  ├─ __init__.py
│  │  ├─ schema.py
│  │  └─ store.py
│  ├─ runtime/
│  │  ├─ __init__.py
│  │  ├─ base.py
│  │  └─ hermes.py
│  ├─ models/
│  │  ├─ __init__.py
│  │  ├─ gateway.py
│  │  └─ openai_compatible.py
│  ├─ tools/
│  │  ├─ __init__.py
│  │  ├─ schema.py
│  │  └─ registry.py
│  ├─ acceptance/
│  │  ├─ __init__.py
│  │  ├─ schema.py
│  │  └─ runner.py
│  ├─ recovery/
│  │  ├─ __init__.py
│  │  └─ checkpoint.py
│  ├─ trace/
│  │  ├─ __init__.py
│  │  ├─ report.py
│  │  └─ templates/run_report.html.j2
│  └─ memory/
│     ├─ __init__.py
│     ├─ schema.py
│     └─ hub.py
├─ tests/
│  ├─ conftest.py
│  ├─ test_cli_init.py
│  ├─ test_event_store.py
│  ├─ test_state_store.py
│  ├─ test_runtime_adapter.py
│  ├─ test_model_gateway.py
│  ├─ test_tool_registry.py
│  ├─ test_acceptance_runner.py
│  ├─ test_checkpoint.py
│  └─ test_trace_report.py
└─ docs/
   ├─ architecture.md
   ├─ development.md
   ├─ events.md
   ├─ acceptance.md
   ├─ recovery.md
   └─ adapters/
      └─ hermes.md
```

不要提交 `/Users/apple/Desktop/Mac_Project/hermes/home/`；该目录包含密钥、数据库、日志和虚拟环境。

---

## 中文可读性标准

每个任务都必须遵守以下标准：

- 公共模块 docstring 必须中文优先。
- 复杂函数必须用简短中文注释说明意图、边界或风险。
- 不要给 `run_id = ...` 这类显而易见的赋值写注释。
- 展示给用户的错误信息必须是可读中文。
- CLI help text 必须是中文。
- README 和 docs 必须中文优先，只在行业术语或代码标识需要时保留英文。
- 每个新增架构概念都必须写入 `docs/`。
- 每份验收报告必须包含以下中文章节：
  - 任务目标
  - 执行摘要
  - 修改内容
  - 验收结果
  - 未执行检查
  - 风险点
  - 可回放 trace

推荐注释风格：

```python
# 事件写入采用 append-only 策略，避免恢复时因为中间状态覆盖而丢失审计线索。
store.append(event)
```

避免这种无效注释：

```python
# 设置 run_id
run_id = make_run_id()
```

---

## 任务 1：项目脚手架和工程工具

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/pyproject.toml`
- 新建：`/Users/apple/Desktop/Mac_Project/README.md`
- 修改：`/Users/apple/Desktop/Mac_Project/.gitignore`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/__init__.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/cli.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_cli_init.py`

- [ ] **步骤 1：创建包元数据**

写入 `pyproject.toml`，并声明本地 CLI 入口：

```toml
[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[project]
name = "local-agentops"
version = "0.1.0"
description = "本地优先的 AgentOps 框架，用于管理 Agent 生命周期、追踪、恢复和验收。"
requires-python = ">=3.11"
dependencies = [
  "jinja2>=3.1.0",
  "pydantic>=2.8.0",
  "requests>=2.32.0",
  "rich>=13.7.0",
  "typer>=0.12.0",
]

[project.optional-dependencies]
dev = [
  "mypy>=1.10.0",
  "pytest>=8.2.0",
  "ruff>=0.5.0",
]

[project.scripts]
agentops = "local_agentops.cli:app"

[tool.ruff]
line-length = 100
target-version = "py311"

[tool.mypy]
python_version = "3.11"
strict = true
warn_unused_ignores = true
warn_return_any = true
```

- [ ] **步骤 2：添加包版本**

写入 `src/local_agentops/__init__.py`:

```python
"""Local AgentOps 本地优先 Agent 工程化框架。"""

__version__ = "0.1.0"
```

- [ ] **步骤 3：编写初始 CLI**

写入 `src/local_agentops/cli.py`:

```python
"""AgentOps CLI 入口。

这里仅负责命令分发，具体业务逻辑放在独立模块，避免 CLI 文件变成大杂烩。
"""

from pathlib import Path

import typer

app = typer.Typer(
    name="agentops",
    help="本地优先 AgentOps 框架：运行、追踪、验收和恢复多 Agent 任务。",
    no_args_is_help=True,
)


@app.command()
def init(project_dir: Path = typer.Argument(Path("."), help="要初始化的项目目录")) -> None:
    """初始化 .agentops 本地状态目录。"""
    state_dir = project_dir / ".agentops"
    state_dir.mkdir(parents=True, exist_ok=True)
    (state_dir / "events").mkdir(exist_ok=True)
    (state_dir / "artifacts").mkdir(exist_ok=True)
    (state_dir / "checkpoints").mkdir(exist_ok=True)
    typer.echo(f"已初始化 AgentOps 项目：{state_dir}")
```

- [ ] **步骤 4：编写第一个 CLI 测试**

写入 `tests/test_cli_init.py`:

```python
from pathlib import Path

from typer.testing import CliRunner

from local_agentops.cli import app


def test_init_creates_agentops_directories(tmp_path: Path) -> None:
    runner = CliRunner()

    result = runner.invoke(app, ["init", str(tmp_path)])

    assert result.exit_code == 0
    assert (tmp_path / ".agentops").is_dir()
    assert (tmp_path / ".agentops" / "events").is_dir()
    assert (tmp_path / ".agentops" / "artifacts").is_dir()
    assert (tmp_path / ".agentops" / "checkpoints").is_dir()
    assert "已初始化 AgentOps 项目" in result.output
```

- [ ] **步骤 5：运行脚手架测试**

运行：

```bash
python -m pytest tests/test_cli_init.py -v
```

预期： one passing test.

- [ ] **步骤 6：提交脚手架变更**

```bash
git add pyproject.toml README.md .gitignore src/local_agentops tests/test_cli_init.py
git commit -m "feat: scaffold local agentops cli"
```

---

## 任务 2：路径、ID 和配置

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/paths.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/ids.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/config.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_state_store.py`

- [ ] **步骤 1：添加稳定 ID 工具函数**

写入 `src/local_agentops/ids.py`:

```python
"""统一 ID 生成规则。

所有 run、step、checkpoint、artifact 都使用带前缀的可读 ID，方便日志检索和人工排查。
"""

from datetime import UTC, datetime
from uuid import uuid4


def make_id(prefix: str) -> str:
    timestamp = datetime.now(UTC).strftime("%Y%m%d%H%M%S")
    return f"{prefix}_{timestamp}_{uuid4().hex[:10]}"


def make_run_id() -> str:
    return make_id("run")


def make_step_id() -> str:
    return make_id("step")


def make_checkpoint_id() -> str:
    return make_id("ckpt")


def make_artifact_id() -> str:
    return make_id("artifact")
```

- [ ] **步骤 2：添加路径解析器**

写入 `src/local_agentops/paths.py`:

```python
"""项目路径解析。

路径模块只负责定位目录，不读取业务数据，避免路径逻辑散落在运行内核里。
"""

from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class AgentOpsPaths:
    project_dir: Path
    state_dir: Path
    events_dir: Path
    artifacts_dir: Path
    checkpoints_dir: Path
    db_path: Path


def resolve_paths(project_dir: Path) -> AgentOpsPaths:
    root = project_dir.resolve()
    state_dir = root / ".agentops"
    return AgentOpsPaths(
        project_dir=root,
        state_dir=state_dir,
        events_dir=state_dir / "events",
        artifacts_dir=state_dir / "artifacts",
        checkpoints_dir=state_dir / "checkpoints",
        db_path=state_dir / "state.sqlite3",
    )


def ensure_state_dirs(paths: AgentOpsPaths) -> None:
    for path in (paths.events_dir, paths.artifacts_dir, paths.checkpoints_dir):
        path.mkdir(parents=True, exist_ok=True)
```

- [ ] **步骤 3：添加类型化配置**

写入 `src/local_agentops/config.py`:

```python
"""AgentOps 配置模型。

配置采用 Pydantic，后续从 YAML/JSON 加载时仍然能保持类型校验。
"""

from pathlib import Path

from pydantic import BaseModel, Field


class ModelProviderConfig(BaseModel):
    name: str
    base_url: str
    api_key_env: str
    default_model: str


class RuntimeConfig(BaseModel):
    adapter: str = "hermes"
    hermes_home: Path = Path("/Users/apple/Desktop/Mac_Project/hermes/home")


class AgentOpsConfig(BaseModel):
    runtime: RuntimeConfig = Field(default_factory=RuntimeConfig)
    models: list[ModelProviderConfig] = Field(default_factory=list)
    max_repair_rounds: int = 3
    max_run_minutes: int = 60
    max_run_cost_usd: float = 5.0
```

- [ ] **步骤 4：测试路径和 ID 行为**

追加到 `tests/test_state_store.py`:

```python
from pathlib import Path

from local_agentops.ids import make_checkpoint_id, make_run_id
from local_agentops.paths import ensure_state_dirs, resolve_paths


def test_resolve_paths_uses_project_local_agentops_dir(tmp_path: Path) -> None:
    paths = resolve_paths(tmp_path)

    assert paths.state_dir == tmp_path.resolve() / ".agentops"
    assert paths.db_path == tmp_path.resolve() / ".agentops" / "state.sqlite3"


def test_ensure_state_dirs_creates_required_directories(tmp_path: Path) -> None:
    paths = resolve_paths(tmp_path)

    ensure_state_dirs(paths)

    assert paths.events_dir.is_dir()
    assert paths.artifacts_dir.is_dir()
    assert paths.checkpoints_dir.is_dir()


def test_ids_are_prefixed() -> None:
    assert make_run_id().startswith("run_")
    assert make_checkpoint_id().startswith("ckpt_")
```

- [ ] **步骤 5：运行测试**

```bash
python -m pytest tests/test_state_store.py -v
```

预期：所有测试通过。

---

## 任务 3：Event Store

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/events/schema.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/events/store.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_event_store.py`
- 新建：`/Users/apple/Desktop/Mac_Project/docs/events.md`

- [ ] **步骤 1：定义事件 schema**

写入 `src/local_agentops/events/schema.py`:

```python
"""事件模型。

事件是 AgentOps 的事实来源。所有模型调用、工具调用、文件变更、测试结果和恢复动作都必须写入事件流。
"""

from datetime import UTC, datetime
from typing import Any, Literal

from pydantic import BaseModel, Field

EventType = Literal[
    "run.started",
    "run.finished",
    "step.started",
    "step.finished",
    "model.called",
    "tool.called",
    "file.changed",
    "test.finished",
    "judge.finished",
    "checkpoint.created",
    "recovery.resumed",
    "error.raised",
]


class AgentOpsEvent(BaseModel):
    event_id: str
    event_type: EventType
    run_id: str
    trace_id: str
    step_id: str | None = None
    timestamp: datetime = Field(default_factory=lambda: datetime.now(UTC))
    payload: dict[str, Any] = Field(default_factory=dict)
```

- [ ] **步骤 2：实现 append-only JSONL 存储**

写入 `src/local_agentops/events/store.py`:

```python
"""append-only 事件存储。

JSONL 便于人工查看和故障恢复；SQLite 索引在后续任务中补充。
"""

import json
from pathlib import Path

from local_agentops.events.schema import AgentOpsEvent


class JsonlEventStore:
    def __init__(self, events_dir: Path) -> None:
        self.events_dir = events_dir
        self.events_dir.mkdir(parents=True, exist_ok=True)

    def _run_file(self, run_id: str) -> Path:
        return self.events_dir / f"{run_id}.jsonl"

    def append(self, event: AgentOpsEvent) -> None:
        # 事件只追加不覆盖，保证 trace 可以完整回放。
        with self._run_file(event.run_id).open("a", encoding="utf-8") as file:
            file.write(event.model_dump_json() + "\n")

    def read_run(self, run_id: str) -> list[AgentOpsEvent]:
        path = self._run_file(run_id)
        if not path.exists():
            return []
        events: list[AgentOpsEvent] = []
        with path.open("r", encoding="utf-8") as file:
            for line in file:
                if line.strip():
                    events.append(AgentOpsEvent.model_validate(json.loads(line)))
        return events
```

- [ ] **步骤 3：测试追加和读取**

写入 `tests/test_event_store.py`:

```python
from local_agentops.events.schema import AgentOpsEvent
from local_agentops.events.store import JsonlEventStore
from local_agentops.ids import make_id


def test_event_store_appends_and_reads_run_events(tmp_path):
    store = JsonlEventStore(tmp_path)
    run_id = "run_test"
    event = AgentOpsEvent(
        event_id=make_id("event"),
        event_type="run.started",
        run_id=run_id,
        trace_id="trace_test",
        payload={"goal": "验证事件流"},
    )

    store.append(event)

    events = store.read_run(run_id)
    assert len(events) == 1
    assert events[0].event_type == "run.started"
    assert events[0].payload["goal"] == "验证事件流"
```

- [ ] **步骤 4：编写事件契约文档**

写入 `docs/events.md`:

```markdown
# 事件模型

AgentOps 把事件作为运行事实来源。每次模型调用、工具调用、测试结果、文件变更、错误和恢复动作都必须记录为事件。

## 基础字段

- `event_id`：事件唯一 ID
- `event_type`：事件类型
- `run_id`：一次任务运行 ID
- `trace_id`：可跨步骤串联的 trace ID
- `step_id`：可选步骤 ID
- `timestamp`：UTC 时间
- `payload`：事件载荷

## 设计约束

- 事件文件只追加，不覆盖。
- 敏感字段写入前必须脱敏。
- 事件 payload 必须能被 JSON 序列化。
- 用户可见报告不展示 API key、token、cookie、一次性连接参数。
```

- [ ] **步骤 5：运行测试**

```bash
python -m pytest tests/test_event_store.py -v
```

预期：所有测试通过。

---

## 任务 4：State Store

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/state/schema.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/state/store.py`
- 修改：`/Users/apple/Desktop/Mac_Project/tests/test_state_store.py`

- [ ] **步骤 1：定义 run 和 step 状态**

写入 `src/local_agentops/state/schema.py`:

```python
"""运行状态模型。

State Store 保存当前状态，Event Store 保存历史事实。两者职责不同，不互相替代。
"""

from datetime import UTC, datetime
from typing import Literal

from pydantic import BaseModel, Field

RunStatus = Literal["created", "running", "passed", "failed", "cancelled", "needs_human"]
StepStatus = Literal["created", "running", "passed", "failed", "skipped"]


class RunState(BaseModel):
    run_id: str
    trace_id: str
    goal: str
    status: RunStatus = "created"
    created_at: datetime = Field(default_factory=lambda: datetime.now(UTC))
    updated_at: datetime = Field(default_factory=lambda: datetime.now(UTC))


class StepState(BaseModel):
    step_id: str
    run_id: str
    name: str
    status: StepStatus = "created"
    checkpoint_id: str | None = None
```

- [ ] **步骤 2：实现 SQLite 状态存储**

写入 `src/local_agentops/state/store.py`:

```python
"""SQLite 状态存储。

SQLite 足够支撑本地 MVP，后续团队版可以替换为 Postgres，而不影响上层接口。
"""

import sqlite3
from pathlib import Path

from local_agentops.state.schema import RunState


class SqliteStateStore:
    def __init__(self, db_path: Path) -> None:
        self.db_path = db_path
        self.db_path.parent.mkdir(parents=True, exist_ok=True)
        self._init_schema()

    def _connect(self) -> sqlite3.Connection:
        connection = sqlite3.connect(self.db_path)
        connection.row_factory = sqlite3.Row
        return connection

    def _init_schema(self) -> None:
        with self._connect() as connection:
            connection.execute(
                """
                CREATE TABLE IF NOT EXISTS runs (
                    run_id TEXT PRIMARY KEY,
                    trace_id TEXT NOT NULL,
                    goal TEXT NOT NULL,
                    status TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    updated_at TEXT NOT NULL
                )
                """
            )

    def upsert_run(self, run: RunState) -> None:
        with self._connect() as connection:
            connection.execute(
                """
                INSERT INTO runs (run_id, trace_id, goal, status, created_at, updated_at)
                VALUES (?, ?, ?, ?, ?, ?)
                ON CONFLICT(run_id) DO UPDATE SET
                    trace_id = excluded.trace_id,
                    goal = excluded.goal,
                    status = excluded.status,
                    updated_at = excluded.updated_at
                """,
                (
                    run.run_id,
                    run.trace_id,
                    run.goal,
                    run.status,
                    run.created_at.isoformat(),
                    run.updated_at.isoformat(),
                ),
            )

    def get_run(self, run_id: str) -> RunState | None:
        with self._connect() as connection:
            row = connection.execute("SELECT * FROM runs WHERE run_id = ?", (run_id,)).fetchone()
        if row is None:
            return None
        return RunState.model_validate(dict(row))
```

- [ ] **步骤 3：添加状态存储测试**

追加到 `tests/test_state_store.py`:

```python
from local_agentops.state.schema import RunState
from local_agentops.state.store import SqliteStateStore


def test_state_store_saves_and_reads_run(tmp_path: Path) -> None:
    store = SqliteStateStore(tmp_path / "state.sqlite3")
    run = RunState(run_id="run_test", trace_id="trace_test", goal="整理仓库")

    store.upsert_run(run)

    loaded = store.get_run("run_test")
    assert loaded is not None
    assert loaded.goal == "整理仓库"
    assert loaded.status == "created"
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_state_store.py -v
```

预期：所有测试通过。

---

## 任务 5：Runtime Adapter 接口

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/runtime/base.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_runtime_adapter.py`

- [ ] **步骤 1：定义 runtime 契约**

写入 `src/local_agentops/runtime/base.py`:

```python
"""Agent Runtime Adapter 接口。

内核只依赖这个接口，不直接依赖 Hermes、Codex 或 Claude Code。
"""

from abc import ABC, abstractmethod
from collections.abc import Iterator
from pydantic import BaseModel, Field


class RuntimeEvent(BaseModel):
    event_type: str
    message: str
    payload: dict[str, object] = Field(default_factory=dict)


class RuntimeSnapshot(BaseModel):
    adapter_name: str
    run_id: str
    payload: dict[str, object] = Field(default_factory=dict)


class AgentRuntimeAdapter(ABC):
    name: str

    @abstractmethod
    def start(self) -> None:
        raise NotImplementedError

    @abstractmethod
    def send_task(self, run_id: str, task: str) -> str:
        raise NotImplementedError

    @abstractmethod
    def stream_events(self, run_id: str) -> Iterator[RuntimeEvent]:
        raise NotImplementedError

    @abstractmethod
    def pause(self, run_id: str) -> None:
        raise NotImplementedError

    @abstractmethod
    def resume(self, run_id: str) -> None:
        raise NotImplementedError

    @abstractmethod
    def cancel(self, run_id: str) -> None:
        raise NotImplementedError

    @abstractmethod
    def snapshot(self, run_id: str) -> RuntimeSnapshot:
        raise NotImplementedError

    @abstractmethod
    def restore(self, snapshot: RuntimeSnapshot) -> None:
        raise NotImplementedError
```

- [ ] **步骤 2：用 fake adapter 添加契约测试**

写入 `tests/test_runtime_adapter.py`:

```python
from collections.abc import Iterator

from local_agentops.runtime.base import AgentRuntimeAdapter, RuntimeEvent, RuntimeSnapshot


class FakeAdapter(AgentRuntimeAdapter):
    name = "fake"

    def __init__(self) -> None:
        self.started = False
        self.cancelled: set[str] = set()

    def start(self) -> None:
        self.started = True

    def send_task(self, run_id: str, task: str) -> str:
        return f"{run_id}:{task}"

    def stream_events(self, run_id: str) -> Iterator[RuntimeEvent]:
        yield RuntimeEvent(event_type="message", message=f"{run_id} started")

    def pause(self, run_id: str) -> None:
        return None

    def resume(self, run_id: str) -> None:
        return None

    def cancel(self, run_id: str) -> None:
        self.cancelled.add(run_id)

    def snapshot(self, run_id: str) -> RuntimeSnapshot:
        return RuntimeSnapshot(adapter_name=self.name, run_id=run_id)

    def restore(self, snapshot: RuntimeSnapshot) -> None:
        return None


def test_runtime_adapter_contract() -> None:
    adapter = FakeAdapter()

    adapter.start()
    task_id = adapter.send_task("run_test", "实现功能")
    events = list(adapter.stream_events("run_test"))
    snapshot = adapter.snapshot("run_test")
    adapter.cancel("run_test")

    assert adapter.started is True
    assert task_id == "run_test:实现功能"
    assert events[0].message == "run_test started"
    assert snapshot.adapter_name == "fake"
    assert "run_test" in adapter.cancelled
```

- [ ] **步骤 3：运行测试**

```bash
python -m pytest tests/test_runtime_adapter.py -v
```

预期：所有测试通过。

---

## 任务 6：Hermes Adapter MVP

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/runtime/hermes.py`
- 新建：`/Users/apple/Desktop/Mac_Project/docs/adapters/hermes.md`
- 修改：`/Users/apple/Desktop/Mac_Project/tests/test_runtime_adapter.py`

- [ ] **步骤 1：实现 Hermes 命令适配器**

写入 `src/local_agentops/runtime/hermes.py`:

```python
"""Hermes Runtime Adapter。

Hermes 是第一个被接入的 Agent Runtime。这里把它封装成适配器，避免内核直接依赖 Hermes 的内部实现。
"""

import os
import subprocess
from collections.abc import Iterator
from pathlib import Path

from local_agentops.runtime.base import AgentRuntimeAdapter, RuntimeEvent, RuntimeSnapshot


class HermesAdapter(AgentRuntimeAdapter):
    name = "hermes"

    def __init__(self, hermes_home: Path) -> None:
        self.hermes_home = hermes_home

    def _env(self) -> dict[str, str]:
        env = os.environ.copy()
        env["HERMES_HOME"] = str(self.hermes_home)
        return env

    def start(self) -> None:
        if not self.hermes_home.exists():
            raise RuntimeError(f"Hermes 主目录不存在：{self.hermes_home}")

    def send_task(self, run_id: str, task: str) -> str:
        # MVP 采用同步调用，后续再升级为长任务流式事件。
        result = subprocess.run(
            ["hermes", "-z", task],
            env=self._env(),
            text=True,
            capture_output=True,
            check=False,
            timeout=600,
        )
        if result.returncode != 0:
            raise RuntimeError(f"Hermes 执行失败：{result.stderr.strip()}")
        return result.stdout.strip()

    def stream_events(self, run_id: str) -> Iterator[RuntimeEvent]:
        yield RuntimeEvent(
            event_type="runtime.note",
            message="Hermes MVP adapter 当前使用同步执行。",
            payload={"run_id": run_id},
        )

    def pause(self, run_id: str) -> None:
        raise RuntimeError("Hermes MVP adapter 暂不支持 pause。")

    def resume(self, run_id: str) -> None:
        raise RuntimeError("Hermes MVP adapter 暂不支持 runtime-level resume，请使用 AgentOps checkpoint resume。")

    def cancel(self, run_id: str) -> None:
        return None

    def snapshot(self, run_id: str) -> RuntimeSnapshot:
        return RuntimeSnapshot(
            adapter_name=self.name,
            run_id=run_id,
            payload={"hermes_home": str(self.hermes_home)},
        )

    def restore(self, snapshot: RuntimeSnapshot) -> None:
        self.hermes_home = Path(str(snapshot.payload["hermes_home"]))
```

- [ ] **步骤 2：添加 Hermes 文档**

写入 `docs/adapters/hermes.md`:

```markdown
# Hermes Adapter

Hermes 在本框架中是 Runtime Adapter，不是框架内核。

## 本机路径

- Hermes Home：`/Users/apple/Desktop/Mac_Project/hermes/home`
- 兼容链接：`~/.hermes`

## MVP 行为

- `send_task()` 使用 `hermes -z` 做同步执行。
- Hermes 的内部记忆和 MCP 能力继续由 Hermes 管理。
- AgentOps 负责外层事件、状态、验收、trace、恢复。

## 限制

- MVP 不依赖 Hermes 内部数据库。
- MVP 不解析 Hermes 私有日志里的敏感字段。
- pause/resume 先由 AgentOps checkpoint 层实现。
```

- [ ] **步骤 3：添加 snapshot 测试**

追加到 `tests/test_runtime_adapter.py`:

```python
from pathlib import Path

from local_agentops.runtime.hermes import HermesAdapter


def test_hermes_adapter_snapshot_round_trip(tmp_path: Path) -> None:
    adapter = HermesAdapter(tmp_path)

    snapshot = adapter.snapshot("run_test")
    restored = HermesAdapter(Path("/tmp/unused"))
    restored.restore(snapshot)

    assert restored.hermes_home == tmp_path
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_runtime_adapter.py -v
```

预期：所有测试通过。

---

## 任务 7：Model Gateway

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/models/gateway.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/models/openai_compatible.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_model_gateway.py`

- [ ] **步骤 1：定义网关模型**

写入 `src/local_agentops/models/gateway.py`:

```python
"""模型网关接口。

模型网关负责路由、预算和审计。具体供应商实现放在独立 provider 文件中。
"""

from abc import ABC, abstractmethod
from pydantic import BaseModel, Field


class ModelRequest(BaseModel):
    task_type: str
    prompt: str
    preferred_model: str | None = None
    max_cost_usd: float | None = None


class ModelResponse(BaseModel):
    provider: str
    model: str
    output: str
    prompt_tokens: int = 0
    completion_tokens: int = 0
    cost_usd: float = 0.0
    metadata: dict[str, object] = Field(default_factory=dict)


class ModelProvider(ABC):
    name: str

    @abstractmethod
    def complete(self, request: ModelRequest) -> ModelResponse:
        raise NotImplementedError
```

- [ ] **步骤 2：实现 OpenAI-compatible provider 外壳**

写入 `src/local_agentops/models/openai_compatible.py`:

```python
"""OpenAI-compatible 模型供应商。

DeepSeek、OpenAI、vLLM、LiteLLM 都可以通过这个协议接入。
"""

import os

import requests

from local_agentops.models.gateway import ModelProvider, ModelRequest, ModelResponse


class OpenAICompatibleProvider(ModelProvider):
    def __init__(self, name: str, base_url: str, api_key_env: str, default_model: str) -> None:
        self.name = name
        self.base_url = base_url.rstrip("/")
        self.api_key_env = api_key_env
        self.default_model = default_model

    def complete(self, request: ModelRequest) -> ModelResponse:
        api_key = os.environ.get(self.api_key_env)
        if not api_key:
            raise RuntimeError(f"缺少模型密钥环境变量：{self.api_key_env}")

        model = request.preferred_model or self.default_model
        response = requests.post(
            f"{self.base_url}/chat/completions",
            headers={"Authorization": f"Bearer {api_key}"},
            json={
                "model": model,
                "messages": [{"role": "user", "content": request.prompt}],
            },
            timeout=60,
        )
        response.raise_for_status()
        data = response.json()
        usage = data.get("usage", {})
        return ModelResponse(
            provider=self.name,
            model=model,
            output=data["choices"][0]["message"]["content"],
            prompt_tokens=int(usage.get("prompt_tokens", 0)),
            completion_tokens=int(usage.get("completion_tokens", 0)),
            metadata={"task_type": request.task_type},
        )
```

- [ ] **步骤 3：单元测试缺失密钥行为**

写入 `tests/test_model_gateway.py`:

```python
import pytest

from local_agentops.models.gateway import ModelRequest
from local_agentops.models.openai_compatible import OpenAICompatibleProvider


def test_openai_compatible_provider_requires_api_key(monkeypatch) -> None:
    monkeypatch.delenv("TEST_MODEL_KEY", raising=False)
    provider = OpenAICompatibleProvider(
        name="test",
        base_url="https://example.com/v1",
        api_key_env="TEST_MODEL_KEY",
        default_model="test-model",
    )

    with pytest.raises(RuntimeError, match="缺少模型密钥环境变量"):
        provider.complete(ModelRequest(task_type="judge", prompt="hello"))
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_model_gateway.py -v
```

预期：所有测试通过。

---

## 任务 8：Tool Registry

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/tools/schema.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/tools/registry.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_tool_registry.py`

- [ ] **步骤 1：定义工具元数据**

写入 `src/local_agentops/tools/schema.py`:

```python
"""工具注册模型。

Agent 只能调用注册过的工具，工具必须声明权限、风险和审计策略。
"""

from typing import Literal

from pydantic import BaseModel, Field

RiskLevel = Literal["low", "medium", "high", "critical"]
Permission = Literal["read", "write", "network", "shell", "browser", "secret"]


class ToolDefinition(BaseModel):
    name: str
    description: str
    schema_: dict[str, object] = Field(default_factory=dict, alias="schema")
    permissions: list[Permission]
    risk_level: RiskLevel = "low"
    timeout_seconds: int = 60
    retry_count: int = 0
    sandbox_policy: str = "local"
    audit_policy: str = "record_inputs_outputs"
    owner: str = "local"
    version: str = "0.1.0"
```

- [ ] **步骤 2：实现注册表**

写入 `src/local_agentops/tools/registry.py`:

```python
"""本地工具注册表。"""

from local_agentops.tools.schema import ToolDefinition


class ToolRegistry:
    def __init__(self) -> None:
        self._tools: dict[str, ToolDefinition] = {}

    def register(self, tool: ToolDefinition) -> None:
        if tool.name in self._tools:
            raise RuntimeError(f"工具已注册：{tool.name}")
        self._tools[tool.name] = tool

    def get(self, name: str) -> ToolDefinition:
        try:
            return self._tools[name]
        except KeyError as exc:
            raise RuntimeError(f"工具未注册：{name}") from exc

    def list_tools(self) -> list[ToolDefinition]:
        return list(self._tools.values())
```

- [ ] **步骤 3：测试注册表行为**

写入 `tests/test_tool_registry.py`:

```python
import pytest

from local_agentops.tools.registry import ToolRegistry
from local_agentops.tools.schema import ToolDefinition


def test_register_and_get_tool() -> None:
    registry = ToolRegistry()
    tool = ToolDefinition(
        name="shell.readonly",
        description="只读 shell 命令",
        permissions=["read", "shell"],
        risk_level="medium",
    )

    registry.register(tool)

    assert registry.get("shell.readonly").risk_level == "medium"


def test_duplicate_tool_is_rejected() -> None:
    registry = ToolRegistry()
    tool = ToolDefinition(name="fs.read", description="读文件", permissions=["read"])
    registry.register(tool)

    with pytest.raises(RuntimeError, match="工具已注册"):
        registry.register(tool)
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_tool_registry.py -v
```

预期：所有测试通过。

---

## 任务 9：Acceptance Runner

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/acceptance/schema.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/acceptance/runner.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_acceptance_runner.py`
- 新建：`/Users/apple/Desktop/Mac_Project/docs/acceptance.md`

- [ ] **步骤 1：定义验收模型**

写入 `src/local_agentops/acceptance/schema.py`:

```python
"""验收模型。

验收报告必须明确说明跑了什么、没跑什么、风险是什么，避免 Agent 自称完成。
"""

from typing import Literal

from pydantic import BaseModel, Field

GateStatus = Literal["passed", "failed", "skipped"]


class AcceptanceGate(BaseModel):
    name: str
    command: list[str]
    status: GateStatus = "skipped"
    stdout: str = ""
    stderr: str = ""
    exit_code: int | None = None


class AcceptanceReport(BaseModel):
    run_id: str
    summary: str
    gates: list[AcceptanceGate] = Field(default_factory=list)
    risks: list[str] = Field(default_factory=list)

    @property
    def passed(self) -> bool:
        return all(gate.status == "passed" for gate in self.gates)
```

- [ ] **步骤 2：实现确定性 gate runner**

写入 `src/local_agentops/acceptance/runner.py`:

```python
"""确定性验收执行器。"""

import subprocess
from pathlib import Path

from local_agentops.acceptance.schema import AcceptanceGate, AcceptanceReport


class AcceptanceRunner:
    def __init__(self, project_dir: Path) -> None:
        self.project_dir = project_dir

    def run_commands(self, run_id: str, gates: list[AcceptanceGate]) -> AcceptanceReport:
        completed: list[AcceptanceGate] = []
        for gate in gates:
            # 每个 gate 单独执行，避免一个失败掩盖后续检查的真实状态。
            result = subprocess.run(
                gate.command,
                cwd=self.project_dir,
                text=True,
                capture_output=True,
                check=False,
                timeout=600,
            )
            completed.append(
                gate.model_copy(
                    update={
                        "status": "passed" if result.returncode == 0 else "failed",
                        "stdout": result.stdout,
                        "stderr": result.stderr,
                        "exit_code": result.returncode,
                    }
                )
            )
        summary = "验收通过" if all(gate.status == "passed" for gate in completed) else "验收失败"
        return AcceptanceReport(run_id=run_id, summary=summary, gates=completed)
```

- [ ] **步骤 3：测试命令 gate 行为**

写入 `tests/test_acceptance_runner.py`:

```python
from pathlib import Path

from local_agentops.acceptance.runner import AcceptanceRunner
from local_agentops.acceptance.schema import AcceptanceGate


def test_acceptance_runner_marks_success(tmp_path: Path) -> None:
    runner = AcceptanceRunner(tmp_path)

    report = runner.run_commands(
        run_id="run_test",
        gates=[AcceptanceGate(name="python version", command=["python", "--version"])],
    )

    assert report.passed is True
    assert report.gates[0].exit_code == 0
    assert report.summary == "验收通过"
```

- [ ] **步骤 4：编写验收模型文档**

写入 `docs/acceptance.md`:

```markdown
# 验收体系

AgentOps 的验收分三层：

## 确定性关卡（Deterministic Gate）

可确定执行的命令，例如 lint、typecheck、unit test、integration test。

## 语义关卡（Semantic Gate）

由 LLM 判断需求匹配度、风险、遗漏项。语义关卡不能替代测试，只能补充测试难以覆盖的语义判断。

## 回归关卡（Regression Gate）

重放历史失败样本和基线用例，用来发现重复犯错。

## 报告要求

每份验收报告必须写清楚：

- 改了什么
- 为什么改
- 跑了哪些测试
- 哪些检查没跑
- 风险点
- 可回放 trace
```

- [ ] **步骤 5：运行测试**

```bash
python -m pytest tests/test_acceptance_runner.py -v
```

预期：所有测试通过。

---

## 任务 10：Recovery Checkpoint

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/recovery/checkpoint.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_checkpoint.py`
- 新建：`/Users/apple/Desktop/Mac_Project/docs/recovery.md`

- [ ] **步骤 1：实现 checkpoint 元数据**

写入 `src/local_agentops/recovery/checkpoint.py`:

```python
"""恢复检查点。

MVP 先保存状态摘要和 git diff 文本，不做全盘文件系统回滚。
"""

from pathlib import Path

from pydantic import BaseModel, Field


class Checkpoint(BaseModel):
    checkpoint_id: str
    run_id: str
    step_id: str | None = None
    description: str
    artifacts: list[str] = Field(default_factory=list)
    git_diff_path: str | None = None


class CheckpointStore:
    def __init__(self, checkpoints_dir: Path) -> None:
        self.checkpoints_dir = checkpoints_dir
        self.checkpoints_dir.mkdir(parents=True, exist_ok=True)

    def save(self, checkpoint: Checkpoint) -> Path:
        path = self.checkpoints_dir / f"{checkpoint.checkpoint_id}.json"
        path.write_text(checkpoint.model_dump_json(indent=2), encoding="utf-8")
        return path

    def load(self, checkpoint_id: str) -> Checkpoint:
        path = self.checkpoints_dir / f"{checkpoint_id}.json"
        if not path.exists():
            raise RuntimeError(f"检查点不存在：{checkpoint_id}")
        return Checkpoint.model_validate_json(path.read_text(encoding="utf-8"))
```

- [ ] **步骤 2：测试 checkpoint 往返读写**

写入 `tests/test_checkpoint.py`:

```python
from local_agentops.recovery.checkpoint import Checkpoint, CheckpointStore


def test_checkpoint_store_round_trip(tmp_path) -> None:
    store = CheckpointStore(tmp_path)
    checkpoint = Checkpoint(
        checkpoint_id="ckpt_test",
        run_id="run_test",
        description="执行前状态",
    )

    path = store.save(checkpoint)
    loaded = store.load("ckpt_test")

    assert path.exists()
    assert loaded.description == "执行前状态"
```

- [ ] **步骤 3：编写恢复边界文档**

写入 `docs/recovery.md`:

```markdown
# 恢复机制

AgentOps 把恢复能力作为一等能力，但 MVP 只承诺项目级恢复，不承诺全系统回滚。

## MVP 能力

- 保存 run、step、artifact、git diff、adapter snapshot。
- 从最近 checkpoint 继续执行。
- 在验收失败后进入 diagnose/patch/re-test 循环。

## 边界

- 不自动恢复未纳入 git 的系统级文件。
- 不自动回滚密钥文件。
- 高风险工具调用必须进入人工确认点。

## 自纠错循环

```text
Plan -> Act -> Observe -> Test -> Judge -> Diagnose -> Patch -> Re-test -> Accept / Escalate
```

默认限制：

- 最大修复轮数：3
- 最大运行时间：60 分钟
- 默认预算：5 美元
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_checkpoint.py -v
```

预期：所有测试通过。

---

## 任务 11：Trace HTML 报告

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/trace/report.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/trace/templates/run_report.html.j2`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_trace_report.py`

- [ ] **步骤 1：实现报告渲染器**

写入 `src/local_agentops/trace/report.py`:

```python
"""Trace 报告生成。"""

from pathlib import Path

from jinja2 import Environment, FileSystemLoader, select_autoescape

from local_agentops.events.schema import AgentOpsEvent


class TraceReportRenderer:
    def __init__(self, template_dir: Path) -> None:
        self.env = Environment(
            loader=FileSystemLoader(template_dir),
            autoescape=select_autoescape(["html"]),
        )

    def render_run(self, run_id: str, events: list[AgentOpsEvent], output_path: Path) -> Path:
        template = self.env.get_template("run_report.html.j2")
        html = template.render(run_id=run_id, events=events)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        output_path.write_text(html, encoding="utf-8")
        return output_path
```

- [ ] **步骤 2：添加 HTML 模板**

写入 `src/local_agentops/trace/templates/run_report.html.j2`:

```html
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="utf-8" />
    <title>AgentOps Trace {{ run_id }}</title>
    <style>
      body { font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif; margin: 32px; }
      table { border-collapse: collapse; width: 100%; }
      th, td { border: 1px solid #ddd; padding: 8px; text-align: left; vertical-align: top; }
      th { background: #f5f5f5; }
      code { white-space: pre-wrap; }
    </style>
  </head>
  <body>
    <h1>AgentOps Trace</h1>
    <p>Run ID：<code>{{ run_id }}</code></p>
    <h2>运行时间线</h2>
    <table>
      <thead>
        <tr>
          <th>时间</th>
          <th>事件</th>
          <th>Step</th>
          <th>Payload</th>
        </tr>
      </thead>
      <tbody>
        {% for event in events %}
        <tr>
          <td>{{ event.timestamp }}</td>
          <td>{{ event.event_type }}</td>
          <td>{{ event.step_id or "" }}</td>
          <td><code>{{ event.payload }}</code></td>
        </tr>
        {% endfor %}
      </tbody>
    </table>
  </body>
</html>
```

- [ ] **步骤 3：测试报告生成**

写入 `tests/test_trace_report.py`:

```python
from local_agentops.events.schema import AgentOpsEvent
from local_agentops.trace.report import TraceReportRenderer


def test_trace_report_renderer_creates_html(tmp_path) -> None:
    template_dir = tmp_path / "templates"
    template_dir.mkdir()
    (template_dir / "run_report.html.j2").write_text(
        "<html><body>{{ run_id }}{% for event in events %}{{ event.event_type }}{% endfor %}</body></html>",
        encoding="utf-8",
    )
    renderer = TraceReportRenderer(template_dir)
    event = AgentOpsEvent(
        event_id="event_test",
        event_type="run.started",
        run_id="run_test",
        trace_id="trace_test",
    )

    output = renderer.render_run("run_test", [event], tmp_path / "report.html")

    html = output.read_text(encoding="utf-8")
    assert "run_test" in html
    assert "run.started" in html
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_trace_report.py -v
```

预期：所有测试通过。

---

## 任务 12：CLI 集成

**文件：**
- 修改：`/Users/apple/Desktop/Mac_Project/src/local_agentops/cli.py`
- 修改：`/Users/apple/Desktop/Mac_Project/tests/test_cli_init.py`

- [ ] **步骤 1：把路径模块接入 init 命令**

将 `src/local_agentops/cli.py` 里的 `init()` 函数体替换为：

```python
    paths = resolve_paths(project_dir)
    ensure_state_dirs(paths)
    typer.echo(f"已初始化 AgentOps 项目：{paths.state_dir}")
```

添加导入：

```python
from local_agentops.paths import ensure_state_dirs, resolve_paths
```

- [ ] **步骤 2：添加可读提示的命令入口**

向 `src/local_agentops/cli.py` 追加命令：

```python
@app.command()
def run(task: str = typer.Argument(..., help="要交给 Agent 执行的任务")) -> None:
    """运行一次 Agent 任务。"""
    typer.echo(f"准备运行任务：{task}")
    typer.echo("MVP 下一步会接入 Event Store、HermesAdapter 和 AcceptanceRunner。")


@app.command()
def trace(run_id: str = typer.Argument(..., help="要查看的 run_id")) -> None:
    """查看一次运行的 trace。"""
    typer.echo(f"Trace 查询入口已创建：{run_id}")


@app.command()
def report(run_id: str = typer.Argument(..., help="要生成报告的 run_id")) -> None:
    """生成本地 HTML 验收报告。"""
    typer.echo(f"报告生成入口已创建：{run_id}")


@app.command()
def resume(checkpoint_id: str = typer.Argument(..., help="要恢复的 checkpoint_id")) -> None:
    """从检查点恢复任务。"""
    typer.echo(f"恢复入口已创建：{checkpoint_id}")


@app.command()
def doctor() -> None:
    """检查本机 AgentOps 运行环境。"""
    typer.echo("AgentOps doctor：CLI 可用。")
```

- [ ] **步骤 3：添加 CLI 冒烟测试**

追加到 `tests/test_cli_init.py`:

```python
def test_doctor_command_runs() -> None:
    runner = CliRunner()

    result = runner.invoke(app, ["doctor"])

    assert result.exit_code == 0
    assert "CLI 可用" in result.output
```

- [ ] **步骤 4：运行测试**

```bash
python -m pytest tests/test_cli_init.py -v
```

预期：所有测试通过。

---

## 任务 13：Memory Hub MVP

**文件：**
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/memory/schema.py`
- 新建：`/Users/apple/Desktop/Mac_Project/src/local_agentops/memory/hub.py`
- 新建：`/Users/apple/Desktop/Mac_Project/docs/architecture.md`

- [ ] **步骤 1：定义记忆模型**

写入 `src/local_agentops/memory/schema.py`:

```python
"""记忆模型。

记忆不是聊天记录，而是带来源、置信度、范围和敏感级别的工程资产。
"""

from typing import Literal

from pydantic import BaseModel, Field

MemoryKind = Literal[
    "session",
    "project",
    "agent",
    "user_preference",
    "validation",
]
Sensitivity = Literal["public", "internal", "secret"]


class MemoryItem(BaseModel):
    memory_id: str
    kind: MemoryKind
    text: str
    source: str
    confidence: float = 0.8
    scope: str = "project"
    sensitivity: Sensitivity = "internal"
    tags: list[str] = Field(default_factory=list)
```

- [ ] **步骤 2：实现用于 MVP 测试的内存版 hub**

写入 `src/local_agentops/memory/hub.py`:

```python
"""Memory Hub MVP。

第一版先使用内存实现验证接口，持久化和向量检索在后续任务中加入。
"""

from local_agentops.memory.schema import MemoryItem


class MemoryHub:
    def __init__(self) -> None:
        self._items: list[MemoryItem] = []

    def add(self, item: MemoryItem) -> None:
        self._items.append(item)

    def search_by_tag(self, tag: str) -> list[MemoryItem]:
        return [item for item in self._items if tag in item.tags]
```

- [ ] **步骤 3：添加架构文档**

写入 `docs/architecture.md`:

```markdown
# 本地优先 AgentOps 架构

AgentOps 采用“内核 + 插件 + 控制平面”的路线，但 MVP 先实现本地内核。

## 三层结构

### 控制平面（Control Plane）

负责项目、配置、Agent 定义、策略、工作流和插件元数据。

### 运行内核（Runtime Kernel）

负责 Runtime Adapter、Tool Runtime、Model Gateway、Memory Hub、验收和恢复。

### 数据与可观测性（Data & Observability）

负责 Event Store、State Store、Artifact Store、Vector Store 和 Trace Report。

## 第一原则

- 本地优先，云端可选。
- Hermes 是 Runtime Adapter，不是框架本体。
- 所有行为事件化。
- 状态可恢复是第一等能力。
- 自循环纠错必须有预算、轮数、时间和风险边界。
```

- [ ] **步骤 4：新增 memory 测试文件**

新建 `tests/test_memory_hub.py`：

```python
from local_agentops.memory.hub import MemoryHub
from local_agentops.memory.schema import MemoryItem


def test_memory_hub_searches_by_tag() -> None:
    hub = MemoryHub()
    hub.add(
        MemoryItem(
            memory_id="mem_test",
            kind="validation",
            text="历史失败：未运行测试就声称完成。",
            source="acceptance",
            tags=["verification"],
        )
    )

    results = hub.search_by_tag("verification")

    assert len(results) == 1
    assert results[0].kind == "validation"
```

- [ ] **步骤 5：运行测试**

```bash
python -m pytest tests/test_memory_hub.py -v
```

预期：所有测试通过。

---

## 任务 14：文档整理

**文件：**
- 修改：`/Users/apple/Desktop/Mac_Project/README.md`
- 新建：`/Users/apple/Desktop/Mac_Project/docs/development.md`

- [ ] **步骤 1：编写中文优先 README**

写入 `/Users/apple/Desktop/Mac_Project/README.md`:

```markdown
# Local AgentOps

Local AgentOps 是一个本地优先、可扩展到团队和企业部署的多 Agent 开发与验收框架。

它不是单纯“跑 agent”，而是管理 agent 的生命周期：

- 开发
- 运行
- 记忆
- 模型
- 工具
- 日志
- 恢复
- 自检
- 纠错
- 验收
- 复盘

## MVP 命令

```bash
agentops init
agentops run "实现一个功能并完成验收"
agentops trace run_xxx
agentops report run_xxx
agentops resume ckpt_xxx
agentops doctor
```

## 当前适配器

- Hermes：`/Users/apple/Desktop/Mac_Project/hermes/home`

## 安全说明

不要提交 `.agentops/` 中的运行数据，也不要提交 `hermes/home/`。这些目录可能包含日志、token、数据库、模型输出和本地状态。
```

- [ ] **步骤 2：编写开发指南**

写入 `docs/development.md`:

```markdown
# 开发指南

## 本地安装

```bash
python -m pip install -e ".[dev]"
```

## 测试

```bash
python -m pytest -v
ruff check .
mypy src
```

## 注释规范

- 复杂逻辑使用中文注释说明意图。
- 公共模块使用中文 docstring。
- 不为显而易见的赋值写注释。
- 涉及安全、恢复、审计、成本的逻辑必须写说明。

## 文档规范

- 新增模块必须补充 `docs/` 说明。
- 新增 CLI 命令必须补充 README 示例。
- 新增事件类型必须补充 `docs/events.md`。
- 新增验收逻辑必须补充 `docs/acceptance.md`。
```

- [ ] **步骤 3：添加运行状态忽略规则**

追加到 `.gitignore`:

```gitignore
# Local AgentOps 运行状态
/.agentops/
```

- [ ] **步骤 4：运行完整本地验证**

```bash
python -m pytest -v
ruff check .
mypy src
```

预期：

- pytest passes
- ruff exits 0
- mypy exits 0

---

## 任务 15：第一次端到端演示

**文件：**
- 修改：`/Users/apple/Desktop/Mac_Project/src/local_agentops/cli.py`
- 新建：`/Users/apple/Desktop/Mac_Project/tests/test_e2e_local_run.py`

- [ ] **步骤 1：实现最小本地 run 流程**

Add a helper function to `src/local_agentops/cli.py`:

```python
def _write_demo_run(project_dir: Path, task: str) -> str:
    paths = resolve_paths(project_dir)
    ensure_state_dirs(paths)
    run_id = "run_demo"
    event_path = paths.events_dir / f"{run_id}.jsonl"
    event_path.write_text(
        (
            '{"event_id":"event_demo","event_type":"run.started",'
            '"run_id":"run_demo","trace_id":"trace_demo","payload":{"task":"'
            + task
            + '"}}\\n'
        ),
        encoding="utf-8",
    )
    return run_id
```

将 `run()` 命令函数体替换为：

```python
    run_id = _write_demo_run(Path("."), task)
    typer.echo(f"运行已记录：{run_id}")
```

- [ ] **步骤 2：添加端到端 CLI 测试**

写入 `tests/test_e2e_local_run.py`:

```python
from pathlib import Path

from typer.testing import CliRunner

from local_agentops.cli import app


def test_run_command_writes_demo_event(tmp_path: Path, monkeypatch) -> None:
    monkeypatch.chdir(tmp_path)
    runner = CliRunner()

    result = runner.invoke(app, ["run", "生成验收报告"])

    assert result.exit_code == 0
    assert "运行已记录：run_demo" in result.output
    assert (tmp_path / ".agentops" / "events" / "run_demo.jsonl").exists()
```

- [ ] **步骤 3：运行端到端测试**

```bash
python -m pytest tests/test_e2e_local_run.py -v
```

预期：所有测试通过。

- [ ] **步骤 4：在下一轮实现中替换 demo 流程**

本计划完成后，下一份计划要把 `_write_demo_run()` 替换为真实编排链路：

```text
CLI -> State Store -> Event Store -> Runtime Adapter -> Acceptance -> Trace Report -> Checkpoint
```

这一步故意拆到下一份计划中，确保第一版 MVP 先拥有可运行骨架，再继续深入编排能力。

---

## 验证清单

在宣布 MVP 骨架完成前，必须运行以下命令：

```bash
python -m pip install -e ".[dev]"
python -m pytest -v
ruff check .
mypy src
agentops init /tmp/agentops-smoke
agentops doctor
agentops run "本地冒烟测试"
```

预期结果：

- 包安装成功
- 所有测试通过
- lint 检查通过
- 类型检查通过
- `.agentops/` 目录创建成功
- `agentops doctor` 输出中文状态信息
- `agentops run` 记录一条 demo run 事件

---

## 风险控制

- 不要读取或打印 `hermes/home/.env` 里的密钥。
- 不要提交 `.agentops/` 运行状态。
- 不要提交 `hermes/home/`。
- 写入用户可见报告前，必须脱敏包含 token、cookie、key 或一次性连接 URL 的模型 prompt 和工具输出。
- 保持 Runtime Adapter 边界收窄，确保后续可以替换或补充 Hermes。
- Recovery MVP 只覆盖项目状态、git diff 和 artifacts，不承诺全系统回滚。
- 高风险工具必须要求人工确认，例如大量写入 shell 命令、凭据变更、部署、删除或外部计费操作。

---

## 自检

- 需求覆盖：计划覆盖本地 CLI、Event Store、State Store、Runtime Adapter、Hermes Adapter、Model Gateway、Tool Registry、验收、恢复、Trace Report、Memory Hub、中文文档和第一次端到端冒烟流程。
- 占位符扫描：计划避免未定义占位符，并给出具体文件、命令和预期结果。
- 类型一致性：ID、事件模型、run 状态、adapter snapshot、验收报告、checkpoint 和 memory item 在各任务中使用一致字段名。
- 范围检查：计划刻意止步于本地 MVP 骨架；完整编排、Web Console、RBAC 和云端/团队能力留给后续计划。
