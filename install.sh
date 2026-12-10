#!/usr/bin/env bash
# calico-rounded — fcitx5 classic UI 主题安装脚本
#   把 calico-rounded/ 复制到 ~/.local/share/fcitx5/themes/，
#   把附带字体安装到 ~/.local/share/fonts/，
#   并通知运行中的 fcitx5 重载 classicui 配置。
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT/calico-rounded"
FONT_SRC="$ROOT/fonts/fcitx5-wetypex-wechat.ttf"
FONT_FAMILY="WeTypeX WeChat Emoticons v1"
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fcitx5/themes"
FONT_DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fonts"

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

if [[ -f "$FONT_SRC" ]]; then
    info "安装字体：$FONT_FAMILY"
    mkdir -p "$FONT_DEST"
    font_target="$FONT_DEST/fcitx5-wetypex-wechat.ttf"
    if [[ -e "$font_target" ]] && cmp -s "$FONT_SRC" "$font_target"; then
        ok "字体已存在且内容一致，跳过"
    else
        if [[ -e "$font_target" || -L "$font_target" ]]; then
            font_bak="$font_target.bak.$(date +%Y%m%d-%H%M%S)"
            mv "$font_target" "$font_bak"
            warn "已存在字体文件，旧版本备份到 $font_bak"
        fi
        cp "$FONT_SRC" "$font_target"
        ok "字体已安装到 $font_target"
    fi
    if command -v fc-cache >/dev/null 2>&1; then
        fc-cache -f "$FONT_DEST" >/dev/null 2>&1 && ok "字体缓存已刷新"
    else
        warn "未找到 fc-cache，请手动刷新字体缓存"
    fi
else
    warn "仓库中缺少 fonts/fcitx5-wetypex-wechat.ttf，跳过字体安装"
fi

if command -v gdbus >/dev/null 2>&1 && \
   gdbus call --session --dest org.fcitx.Fcitx5 --object-path /controller \
       --method org.fcitx.Fcitx.Controller1.ReloadAddonConfig classicui >/dev/null 2>&1; then
    ok "已通知 fcitx5 重载 classicui"
elif command -v fcitx5-remote >/dev/null 2>&1; then
    fcitx5-remote -r >/dev/null 2>&1 && ok "已重载 fcitx5 全局配置"
fi

cat <<EOF

启用主题：
  fcitx5-configtool → 附加组件 → 经典用户界面 → 主题选择 “Calico Rounded”
或编辑 ~/.config/fcitx5/conf/classicui.conf：
  Theme=calico-rounded

候选字号由 classicui.conf 的 Font 控制（主题里不设字体）。配合附带字体：
  Font=$FONT_FAMILY 9

该字体只含微信表情私用区字形（U+10F000–U+10F09B），汉字和拉丁字母会自动回退到系统字体。
EOF
