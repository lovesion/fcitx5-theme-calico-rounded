#!/usr/bin/env bash
# 从 SVG 重新生成同尺寸 PNG。
# 微信 4.x 内嵌的 fcitx5-qt 候选窗不支持 SVG，所以 theme.conf 引用的是 PNG。
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/calico-rounded"

command -v rsvg-convert >/dev/null 2>&1 || {
    echo "需要 rsvg-convert（Arch: pacman -S librsvg）" >&2
    exit 1
}

svg_size() { # $1=svg  $2=width|height
    local v
    v=$(grep -o -m1 -E "(^|[[:space:]])$2=\"[0-9.]+\"" "$1" \
        | head -1 | grep -o -E '[0-9.]+')
    printf '%s' "${v:-0}"
}

for name in panel highlight prev next; do
    w=$(svg_size "$name.svg" width); w=${w%.*}
    h=$(svg_size "$name.svg" height); h=${h%.*}
    [[ "$w" -gt 0 && "$h" -gt 0 ]] || { echo "无法读取 $name.svg 尺寸" >&2; exit 1; }
    rsvg-convert -w "$w" -h "$h" -o "$name.png" "$name.svg"
    echo "  $name.svg -> $name.png (${w}x${h})"
done

echo "PNG 已更新。"
