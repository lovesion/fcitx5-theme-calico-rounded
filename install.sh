#!/usr/bin/env bash
# calico-rounded — fcitx5 classic UI 主题安装脚本
#   把 calico-rounded/ 复制到 ~/.local/share/fcitx5/themes/，
#   并通知运行中的 fcitx5 重载 classicui 配置。
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/calico-rounded"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fcitx5/themes"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[✓]\033[0m %s\n' "$*"; }

[[ -f "$SRC/theme.conf" ]] || { warn "找不到 $SRC/theme.conf，请在仓库根目录运行"; exit 1; }

info "目标目录：$DEST"
mkdir -p "$DEST"

if [[ -e "$DEST/calico-rounded" ]]; then
    bak="$DEST/calico-rounded.bak.$(date +%Y%m%d-%H%M%S)"
    mv "$DEST/calico-rounded" "$bak"
    warn "已存在同名主题，旧版本备份到 $bak"
fi

cp -a "$SRC" "$DEST/calico-rounded"
ok "主题已安装到 $DEST/calico-rounded"

if command -v gdbus >/dev/null 2>&1 && \
   gdbus call --session --dest org.fcitx.Fcitx5 --object-path /controller \
       --method org.fcitx.Fcitx.Controller1.ReloadAddonConfig classicui >/dev/null 2>&1; then
    ok "已通知 fcitx5 重载 classicui"
elif command -v fcitx5-remote >/dev/null 2>&1; then
    fcitx5-remote -r >/dev/null 2>&1 && ok "已重载 fcitx5 全局配置"
fi

cat <<'EOF'

启用主题：
  fcitx5-configtool → 附加组件 → 经典用户界面 → 主题选择 “Calico Rounded”
或编辑 ~/.config/fcitx5/conf/classicui.conf：
  Theme=calico-rounded

候选字号由 classicui.conf 的 Font 控制（主题里不设字体），例如：
  Font=Sans 9
EOF
