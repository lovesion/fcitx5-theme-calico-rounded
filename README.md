[English](README.en.md) · [简体中文](README.md)

# calico-rounded — fcitx5 候选窗主题

紧凑、圆角的 fcitx5 Classic UI 主题。候选窗比默认主题更矮，内边距更紧，选中高亮贴着候选词，适合小字号候选窗。

![预览](preview.png)

## 特点

- 深色半透明圆角面板 + 蓝色描边选中高亮
- 紧凑尺寸（字号 9 时）：候选窗约 30px 高，高亮约 22px
- 同时提供 SVG 与 PNG 资源；`theme.conf` 默认引用 PNG——微信 4.x 内嵌的 fcitx5-qt 候选窗没有 SVG 解码能力，只认 PNG
- 附带微信表情字体 `WeTypeX WeChat Emoticons v1`，让 wetypex 的表情候选不再显示为豆腐块
- 只依赖 fcitx5 自带的 `classicui`，不需要额外插件
- 已在 fcitx5 5.1.25 / fcitx5-qt 5.1.17 / 微信 4.x 上使用

## 安装

```sh
git clone https://github.com/lovesion/fcitx5-theme-calico-rounded.git
cd fcitx5-theme-calico-rounded
./install.sh
```

手动安装：

```sh
mkdir -p ~/.local/share/fcitx5/themes ~/.local/share/fonts
cp -r calico-rounded ~/.local/share/fcitx5/themes/
cp fonts/fcitx5-wetypex-wechat.ttf ~/.local/share/fonts/
fc-cache -f
```

## 启用

`fcitx5-configtool` → 附加组件 → 经典用户界面 → 主题选择 **Calico Rounded**，或直接编辑 `~/.config/fcitx5/conf/classicui.conf`：

```ini
Theme=calico-rounded
```

主题不设置字体和字号，由 `classicui.conf` 的 `Font` 控制。配合仓库自带的字体，小字号推荐：

```ini
Font=WeTypeX WeChat Emoticons v1 9
```

> 用整数号。微信内嵌候选窗的字体解析只接受整数（`Sans 9` 可以，`Sans 9.5` 会被当成字体族名，字号回落到默认值）。

让改动立即生效：

```sh
gdbus call --session --dest org.fcitx.Fcitx5 --object-path /controller \
  --method org.fcitx.Fcitx.Controller1.ReloadAddonConfig classicui
```

> `fcitx5-remote -r` 只重载全局配置，不会重载 classicui 的主题和字号。

## 字体

仓库里的 `fonts/fcitx5-wetypex-wechat.ttf` 是随 wetypex 分发的微信表情字体，`install.sh` 会把它装到 `~/.local/share/fonts/` 并刷新字体缓存。手动安装：

```sh
mkdir -p ~/.local/share/fonts
cp fonts/fcitx5-wetypex-wechat.ttf ~/.local/share/fonts/
fc-cache -f
```

这个字体**只包含微信表情的私用区字形**（U+10F000–U+10F09B，共 156 个），没有汉字、拉丁字母和标点。Pango 和 Qt 都会按字形逐个回退到系统字体（通常是 Noto Sans / Noto Sans CJK），所以：

- 把 `Font` 设为 `WeTypeX WeChat Emoticons v1 9`，候选窗的行高、宽高与 `Font=Sans 9` 完全一致，字号不用重调；
- 真正起作用的是**把字体装进系统**——装好后，wetypex 的微信表情候选（私用区字符）就能命中该字体，不再显示为豆腐块；
- 不装字体、只用 `Font=Sans 9` 也能正常显示汉字，只是表情候选会缺字形。

字体版权不属于本仓库的 MIT 许可，详见 [`fonts/NOTICE.md`](fonts/NOTICE.md)。

## 调整尺寸

| 想要的效果 | 改哪里 |
| --- | --- |
| 候选窗高度 | `[InputPanel/ContentMargin]`、`[InputPanel/TextMargin]` 的 Top/Bottom |
| 候选窗宽度 | 同上两个块和 `[InputPanel/Highlight/Margin]` 的 Left/Right |
| 高亮大小 | `[InputPanel/Highlight/Margin]`（四边） |
| 高亮圆角 | `calico-rounded/highlight.svg` 的 `rx` |
| 面板圆角 | `calico-rounded/panel.svg` 的 `rx`，需同步 `[InputPanel/Background/Margin]` |

注意 fcitx5 主题的九宫格角块是按 1:1 绘制的，**圆角半径不能大于对应的 Margin**，否则会被切掉。当前配置是 2px 边距 + 2.5px 圆角（略超 0.5px，半透明下看不出）。

改完 SVG 后要重新生成 PNG（微信依赖 PNG）：

```sh
./build-png.sh
```

## 卸载

```sh
rm -rf ~/.local/share/fcitx5/themes/calico-rounded
```

## License

主题、脚本与文档：MIT © 2026 lovesion。

`fonts/fcitx5-wetypex-wechat.ttf` 不在 MIT 许可范围内：字体 `name` 表声明 “Original artwork remains the property of its owner.”，版权归原权利人所有。本仓库只为兼容 wetypex 的微信表情候选而原样附带，不作权利主张；再分发或商用前请自行确认授权，不需要时可删除 `fonts/`。详见 [`fonts/NOTICE.md`](fonts/NOTICE.md)。
