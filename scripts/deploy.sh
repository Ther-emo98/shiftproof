#!/usr/bin/env bash
# 一键把 site/ 发布到 GitHub Pages（gh-pages 分支）
#
# 前置：
#   1. 在 GitHub 上新建一个空仓库（不要初始化 README）
#   2. 确保本机 SSH key 已加到 GitHub（git push 能免密）
#
# 用法：
#   REMOTE=git@github.com:Ther-emo98/shiftproof.git ./scripts/deploy.sh
#
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REMOTE="${REMOTE:-git@github.com:Ther-emo98/shiftproof.git}"
SITE_DIR="$ROOT/site"

if [ ! -f "$SITE_DIR/index.html" ]; then
  echo "找不到 site/index.html" >&2
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

cp -R "$SITE_DIR/." "$TMP/"

cd "$TMP"
git init -q
git checkout -q -b gh-pages
git add -A
git -c commit.gpgsign=false commit -q -m "deploy: shiftproof site"
git remote add origin "$REMOTE"

echo "推送到 $REMOTE (gh-pages)…"
git push -f origin gh-pages

echo ""
echo "✅ 推送完成。接下来一次性操作："
echo "   GitHub → 仓库 → Settings → Pages"
echo "   Source: Deploy from a branch / Branch: gh-pages / 目录: /(root) → Save"
echo ""
echo "   1–2 分钟后访问："
echo "   https://$(echo "$REMOTE" | sed -E 's#.*github.com[:/]([^/]+)/.*#\1#').github.io/$(basename "$REMOTE" .git)/"
