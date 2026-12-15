#!/usr/bin/env bash
# ==================================================
# 生成产品手册 PDF
#   ./build.sh          正式版 → output/catalog.pdf
#   ./build.sh review   审核版 → output/catalog-review.pdf
#                       （包含 draft 产品，每页带水印，给工程师审核用）
# ==================================================
set -eu
cd "$(dirname "$0")"

MODE="${1:-final}"
if [ "$MODE" != "final" ] && [ "$MODE" != "review" ]; then
  echo "用法：./build.sh  或  ./build.sh review"
  exit 1
fi

if ! command -v typst >/dev/null 2>&1; then
  echo "没有找到 typst。Mac 上安装：brew install typst"
  exit 1
fi

# catalog.yaml 里收录的产品编号（形如 "    - ax-200" 的行）
LISTED=$(grep -E '^[[:space:]]+- [a-z0-9-]+[[:space:]]*(#.*)?$' catalog.yaml \
  | sed -E 's/^[[:space:]]+- ([a-z0-9-]+).*/\1/' || true)

echo "== 检查产品清单 =="
errors=0

# 1. 清单里写了，但找不到产品文件
for id in $LISTED; do
  if [ ! -f "products/$id.yaml" ]; then
    echo "  ✗ catalog.yaml 收录了 $id，但没有 products/$id.yaml 这个文件"
    errors=$((errors + 1))
  fi
done

# 2. 逐个产品文件检查状态
for f in products/*.yaml; do
  id=$(basename "$f" .yaml)
  case "$id" in _*) continue ;; esac          # _template 等模板文件跳过
  status=$(grep -E '^status:' "$f" | head -1 | sed -E 's/^status:[[:space:]]*([a-z]*).*/\1/' || true)

  if ! echo "$LISTED" | grep -qx "$id"; then
    if [ "$status" != "retired" ]; then
      echo "  ! $id 有产品文件，但没有收录进 catalog.yaml（是不是忘了加？）"
    fi
  elif [ "$status" = "retired" ]; then
    echo "  · $id 已淘汰，自动跳过（可以从 catalog.yaml 删掉这一行）"
  elif [ "$status" = "draft" ]; then
    echo "  · $id 待审核：正式版不显示，审核版显示"
  fi
done

if [ "$errors" -gt 0 ]; then
  echo "有 $errors 个错误，请先修正。"
  exit 1
fi

mkdir -p output
if [ "$MODE" = "review" ]; then
  OUT="output/catalog-review.pdf"
else
  OUT="output/catalog.pdf"
fi

echo "== 生成 $OUT =="
typst compile --input mode="$MODE" catalog.typ "$OUT"
echo "== 完成 =="
