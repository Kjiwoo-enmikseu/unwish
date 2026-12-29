#!/usr/bin/env bash
# unwish 安装脚本：零第三方依赖，只做文件复制与规则追加
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
HOME_DIR="${HOME:-/root}"
SHARED_DIR="$HOME_DIR/.unwish"

usage() {
  cat <<'EOF'
用法: ./install.sh <目标>

目标:
  claude     安装为 Claude Code Skill (~/.claude/skills/unwish)
  cursor     在当前项目写入 .cursor/rules/unwish.mdc
  windsurf   在当前项目 .windsurfrules 追加引用
  generic    在当前项目 AGENTS.md 追加引用
  all        执行 claude + cursor + windsurf + generic

说明:
  所有目标都会先把完整资料复制到 ~/.unwish/ 作为共享源。
  已有文件不会被覆盖；追加前会检查是否已存在引用。
  升级 Skill 内容时，请手动同步 ~/.unwish/ 与工具侧落点中已有的文件。
EOF
}

copy_file_if_missing() {
  local src="$1" dst="$2"
  if [ -e "$dst" ]; then
    echo "· 已存在，跳过：$dst"
  else
    cp "$src" "$dst"
    echo "✓ 已写入：$dst"
  fi
}

copy_tree_if_missing() {
  local src="$1" dst="$2"
  mkdir -p "$dst"
  local f rel copied=0 skipped=0
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"
    if [ -e "$dst/$rel" ]; then
      skipped=$((skipped + 1))
      continue
    fi
    mkdir -p "$(dirname "$dst/$rel")"
    cp "$f" "$dst/$rel"
    copied=$((copied + 1))
  done < <(find "$src" -type f -print0)
  echo "✓ 同步 $dst（新增 $copied 个，已有 $skipped 个未覆盖）"
}

copy_shared() {
  mkdir -p "$SHARED_DIR"
  copy_file_if_missing "$SRC_DIR/SKILL.md" "$SHARED_DIR/SKILL.md"
  copy_tree_if_missing "$SRC_DIR/references" "$SHARED_DIR/references"
  copy_tree_if_missing "$SRC_DIR/templates" "$SHARED_DIR/templates"
}

append_if_missing() {
  local file="$1" marker="$2" text="$3"
  if [ -f "$file" ] && grep -qF "$marker" "$file"; then
    echo "· 已存在引用，跳过：$file"
    return
  fi
  printf '\n%s\n' "$text" >> "$file"
  echo "✓ 已追加到 $file"
}

install_claude() {
  local target="$HOME_DIR/.claude/skills/unwish"
  mkdir -p "$target"
  copy_file_if_missing "$SRC_DIR/SKILL.md" "$target/SKILL.md"
  copy_tree_if_missing "$SRC_DIR/references" "$target/references"
  copy_tree_if_missing "$SRC_DIR/templates" "$target/templates"
  echo "✓ Claude Code Skill 已安装：$target"
}

install_cursor() {
  local dir=".cursor/rules"
  local file="$dir/unwish.mdc"
  mkdir -p "$dir"
  if [ -f "$file" ]; then
    echo "· 已存在，跳过：$file"
    return
  fi
  {
    printf -- '---\n'
    printf -- 'description: 把模糊想法拆成可验收规格与分阶段提示词；用于「我有个想法但说不清」「AI 写出来的总不是我要的」「帮我拆需求」\n'
    printf -- 'globs: **/*\n'
    printf -- 'alwaysApply: false\n'
    printf -- '---\n\n'
    printf -- '# unwish · 把愿望翻译成规格\n\n'
    printf -- '完整流程见 %s/SKILL.md，参考细则见 %s/references/，空白骨架见 %s/templates/。\n\n' \
      "$SHARED_DIR" "$SHARED_DIR" "$SHARED_DIR"
    sed '1,/^---$/d' "$SRC_DIR/SKILL.md" | sed '1,/^---$/d'
  } > "$file"
  echo "✓ Cursor 规则已写入：$file"
}

install_windsurf() {
  local text="## unwish · 把愿望翻译成规格
把模糊想法拆成可验收规格与分阶段提示词。完整流程见 $SHARED_DIR/SKILL.md，参考细则见 $SHARED_DIR/references/。"
  append_if_missing ".windsurfrules" "$SHARED_DIR/SKILL.md" "$text"
}

install_generic() {
  local text="## unwish · 把愿望翻译成规格
把模糊想法拆成可验收规格与分阶段提示词。完整流程见 $SHARED_DIR/SKILL.md，参考细则见 $SHARED_DIR/references/，空白骨架见 $SHARED_DIR/templates/。"
  append_if_missing "AGENTS.md" "$SHARED_DIR/SKILL.md" "$text"
}

TARGET="${1:-}"
[ -z "$TARGET" ] && { usage; exit 1; }
case "$TARGET" in
  -h|--help|help) usage; exit 0 ;;
  claude|cursor|windsurf|generic|all) ;;
  *) echo "未知目标: $TARGET" >&2; usage; exit 1 ;;
esac

copy_shared
case "$TARGET" in
  claude)   install_claude ;;
  cursor)   install_cursor ;;
  windsurf) install_windsurf ;;
  generic)  install_generic ;;
  all)      install_claude; install_cursor; install_windsurf; install_generic ;;
  -h|--help|help) usage ;;
  *) echo "未知目标: $TARGET" >&2; usage; exit 1 ;;
esac
