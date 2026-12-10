[English](README.en.md) · [简体中文](README.md)

# calico-rounded — an fcitx5 candidate window theme

A compact, rounded theme for the fcitx5 Classic UI. The candidate window is shorter and tighter than the default, with the selection highlight hugging the candidate text — made for small font sizes.

![preview](preview.png)

## Features

- Dark translucent rounded panel with a blue outlined selection highlight
- Compact geometry (at size 9): candidate window ≈ 30px tall, highlight ≈ 22px
- Ships both SVG and PNG assets; `theme.conf` references PNG because the fcitx5-qt candidate window embedded in WeChat 4.x cannot decode SVG
- Bundles the `WeTypeX WeChat Emoticons v1` font so wetypex emoticon candidates render instead of tofu boxes
- Only needs the bundled `classicui` addon, no extra plugins
- Tested with fcitx5 5.1.25 / fcitx5-qt 5.1.17 / WeChat 4.x

## Install

```sh
git clone https://github.com/lovesion/fcitx5-theme-calico-rounded.git
cd fcitx5-theme-calico-rounded
./install.sh
```

Or copy manually:

```sh
mkdir -p ~/.local/share/fcitx5/themes ~/.local/share/fonts
cp -r calico-rounded ~/.local/share/fcitx5/themes/
cp fonts/fcitx5-wetypex-wechat.ttf ~/.local/share/fonts/
fc-cache -f
```

## Enable

`fcitx5-configtool` → Addons → Classic UI → Theme → **Calico Rounded**, or edit `~/.config/fcitx5/conf/classicui.conf`:

```ini
Theme=calico-rounded
```

The theme does not set a font or size. Use `Font` in `classicui.conf` instead. For a small window with the bundled font:

```ini
Font=WeTypeX WeChat Emoticons v1 9
```

> Use an integer size. The font parser in WeChat's embedded candidate window only accepts integers (`Sans 9` works; `Sans 9.5` is treated as a family name and the size falls back to the default).

Reload without restarting fcitx5:

```sh
gdbus call --session --dest org.fcitx.Fcitx5 --object-path /controller \
  --method org.fcitx.Fcitx.Controller1.ReloadAddonConfig classicui
```

> `fcitx5-remote -r` only reloads the global config; it does not reload classicui's theme or font.

## Font

`fonts/fcitx5-wetypex-wechat.ttf` is the WeChat emoticon font shipped with wetypex. `install.sh` installs it to `~/.local/share/fonts/` and refreshes the font cache. Manually:

```sh
mkdir -p ~/.local/share/fonts
cp fonts/fcitx5-wetypex-wechat.ttf ~/.local/share/fonts/
fc-cache -f
```

The font **only covers the WeChat emoticon private-use block** (U+10F000–U+10F09B, 156 glyphs); it has no CJK, Latin letters or punctuation. Pango and Qt fall back per-glyph to system fonts (usually Noto Sans / Noto Sans CJK), so:

- `Font=WeTypeX WeChat Emoticons v1 9` gives exactly the same line height and window size as `Font=Sans 9` — no need to retune the geometry;
- what actually matters is **installing the font**: once present, wetypex's emoticon candidates (private-use characters) resolve to it instead of tofu;
- without the font, `Font=Sans 9` still renders CJK fine; only emoticon candidates lack glyphs.

The font is not covered by the repository's MIT license — see [`fonts/NOTICE.md`](fonts/NOTICE.md).

## Tuning

| Goal | What to change |
| --- | --- |
| Window height | `Top`/`Bottom` in `[InputPanel/ContentMargin]` and `[InputPanel/TextMargin]` |
| Window width | `Left`/`Right` in the same blocks and `[InputPanel/Highlight/Margin]` |
| Highlight size | all four values in `[InputPanel/Highlight/Margin]` |
| Highlight radius | `rx` in `calico-rounded/highlight.svg` |
| Panel radius | `rx` in `calico-rounded/panel.svg` (and `[InputPanel/Background/Margin]`) |

fcitx5 draws nine-slice corners 1:1, so **the corner radius cannot exceed the matching margin** — it gets clipped otherwise. The current values are 2px margin with a 2.5px radius (0.5px over, invisible at this opacity).

After editing an SVG, regenerate the PNGs (WeChat needs them):

```sh
./build-png.sh
```

## Uninstall

```sh
rm -rf ~/.local/share/fcitx5/themes/calico-rounded
```

## License

Theme, scripts and docs: MIT © 2026 lovesion.

`fonts/fcitx5-wetypex-wechat.ttf` is **not** MIT-licensed: its `name` table states “Original artwork remains the property of its owner.” It is bundled unmodified only so wetypex WeChat emoticon candidates work; no rights are claimed. Check with the rights holder before redistributing or using commercially; delete `fonts/` if you do not need it. See [`fonts/NOTICE.md`](fonts/NOTICE.md).
