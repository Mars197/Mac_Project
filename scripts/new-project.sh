#!/usr/bin/env bash
set -euo pipefail

DEFAULT_ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ROOT_DIR="${MAC_PROJECT_ROOT:-$DEFAULT_ROOT_DIR}"
TEMPLATE_DIR="$ROOT_DIR/templates/project-default"
PROJECTS_DIR="$ROOT_DIR/projects"

usage() {
  echo "用法：scripts/new-project.sh <project-name> \"项目说明\""
  echo "示例：scripts/new-project.sh ai-crm \"AI CRM 实验项目\""
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
  usage
  exit 64
fi

PROJECT_NAME="$1"
PROJECT_DESCRIPTION="${2:-$PROJECT_NAME 项目}"

if [[ ! "$PROJECT_NAME" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
  echo "项目名必须使用小写 kebab-case，例如 local-agentops 或 ai-crm。"
  exit 64
fi

if [[ ! -d "$TEMPLATE_DIR" ]]; then
  echo "模板目录不存在：$TEMPLATE_DIR"
  exit 66
fi

PROJECT_DIR="$PROJECTS_DIR/$PROJECT_NAME"

if [[ -e "$PROJECT_DIR" ]]; then
  echo "项目已存在：$PROJECT_DIR"
  exit 73
fi

mkdir -p "$PROJECT_DIR"

# 复制模板目录。模板中的 scratch 和 .agentops 会被创建，但在项目 git 中被忽略。
cp -R "$TEMPLATE_DIR"/. "$PROJECT_DIR"/

render_template() {
  local source_file="$1"
  local target_file="$2"
  sed \
    -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
    -e "s/{{PROJECT_DESCRIPTION}}/$PROJECT_DESCRIPTION/g" \
    "$source_file" > "$target_file"
}

render_template "$PROJECT_DIR/README.md.template" "$PROJECT_DIR/README.md"
render_template "$PROJECT_DIR/AGENTS.md.template" "$PROJECT_DIR/AGENTS.md"
rm "$PROJECT_DIR/README.md.template" "$PROJECT_DIR/AGENTS.md.template"

# 这两个目录是本地运行态，不进入 git；脚本每次创建，避免模板 clone 后空目录丢失。
mkdir -p "$PROJECT_DIR/scratch" "$PROJECT_DIR/.agentops"

(
  cd "$PROJECT_DIR"
  git init -b main >/dev/null
  git add .gitignore AGENTS.md README.md docs design
  git commit -m "chore: initialize $PROJECT_NAME project" >/dev/null
)

if ! grep -q "^- \`$PROJECT_NAME\`" "$ROOT_DIR/projects/README.md"; then
  {
    echo ""
    echo "- \`$PROJECT_NAME\`：$PROJECT_DESCRIPTION"
  } >> "$ROOT_DIR/projects/README.md"
fi

echo "项目已创建：$PROJECT_DIR"
echo "独立 git 仓库已初始化。"
