#!/usr/bin/env bash
# install.sh 验收测试：零依赖，覆盖四个安装目标与幂等性
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL="$ROOT/install.sh"
BODY_MARKER='用户可见语言铁律'
PASSED=0

pass() { PASSED=$((PASSED + 1)); echo "✓ $1"; }
fail() { echo "✗ $1" >&2; exit 1; }

bash -n "$INSTALL" || fail "install.sh 语法错误"
pass "install.sh 语法检查"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 1) -h 与非法参数不应产生任何副作用
HOME="$TMP/home" bash "$INSTALL" -h >/dev/null
HOME="$TMP/home" bash "$INSTALL" bogus >/dev/null 2>&1 || true
[ ! -e "$TMP/home/.unwish" ] || fail "-h / 非法参数产生了副作用"
pass "-h 与非法参数无副作用"

# 2) 四个目标逐一安装，生成物必须含正文且不含写死的共享目录绝对路径
for target in claude cursor windsurf generic; do
  H="$TMP/home-$target"
  P="$TMP/proj-$target"
  mkdir -p "$H" "$P"
  (cd "$P" && HOME="$H" bash "$INSTALL" "$target" >/dev/null)

  case "$target" in
    claude)   files=("$H/.claude/skills/unwish/SKILL.md") ;;
    cursor)   files=("$P/.cursor/rules/unwish.mdc") ;;
    windsurf) files=("$P/.windsurfrules") ;;
    generic)  files=("$P/AGENTS.md") ;;
  esac

  for f in "${files[@]}"; do
    [ -s "$f" ] || fail "$target: 生成物为空：$f"
    grep -qF "$BODY_MARKER" "$f" || fail "$target: 生成物缺少正文：$f"
    if grep -qE '(\.unwish/|/root/|/home/)' "$f"; then
      fail "$target: 生成物包含本机绝对路径：$f"
    fi
    lines=$(wc -l < "$f")
    [ "$lines" -gt 30 ] || fail "$target: 生成物过短（$lines 行）：$f"
  done
  pass "$target 安装物非空、含正文、无写死绝对路径"
done

# 3) 二次安装幂等，且已有自定义内容不被覆盖
H="$TMP/home-all"
P="$TMP/proj-all"
mkdir -p "$H" "$P"
(cd "$P" && HOME="$H" bash "$INSTALL" all >/dev/null)
printf '\n自定义内容请勿覆盖\n' >> "$P/.windsurfrules"
(cd "$P" && HOME="$H" bash "$INSTALL" all >/dev/null)
grep -qF '自定义内容请勿覆盖' "$P/.windsurfrules" || fail "二次安装覆盖了已有内容"
[ "$(grep -cF '## unwish · 把愿望翻译成规格' "$P/.windsurfrules")" -eq 1 ] || fail ".windsurfrules 重复追加"
[ "$(grep -cF '## unwish · 把愿望翻译成规格' "$P/AGENTS.md")" -eq 1 ] || fail "AGENTS.md 重复追加"
[ "$(grep -cF "$BODY_MARKER" "$P/.cursor/rules/unwish.mdc")" -eq 1 ] || fail ".cursor 规则重复写入"
pass "二次安装幂等、已有内容不覆盖"

echo "全部通过：$PASSED 项"
