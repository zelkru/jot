<p align="center">
  <img src="assets/logo.svg" width="96" alt="jot logo">
</p>

<h1 align="center">jot</h1>

<p align="center">
  <strong>A tiny, native notepad for Windows.</strong><br>
  Translucent, tabbed, live Markdown. Installed or portable.<br>
  Styled with <a href="https://github.com/zelkru/ash">Ash</a>.
</p>

<p align="center">
  <a href="https://jot.euxora.net">Website</a> &nbsp;·&nbsp;
  <a href="https://github.com/zelkru/jot/releases/latest">Download</a>
</p>

<p align="center">
  <img src="docs/editor.webp" alt="A Markdown note in jot, with three tabs, line numbers and styled headings, tasks and links">
</p>

- **Live Markdown.** Headings, bold, italic, code, quotes, lists, tasks and links are styled as you type.
- **Tabs.** Several files in one window. The tab strip hides when only one is open.
- **Focus mode.** Everything disappears except your text, and all but the current paragraph is dimmed.
- **Yours.** Any installed font at any size, adjustable translucency, optional line numbers and word wrap.
- **Careful with files.** Asks before closing unsaved changes, and handles UTF-8 and CRLF.

<p align="center">
  <img src="docs/focus.webp" width="49%" alt="Focus mode with one paragraph lit and the rest dimmed">
  <img src="docs/keys.webp" width="49%" alt="The keybinds overlay">
</p>

## Get it

- **[Installer](https://github.com/zelkru/jot/releases/latest/download/jot-setup.exe)**: installs for your user, with no administrator rights.
- **[Portable](https://github.com/zelkru/jot/releases/latest/download/jot.exe)**: a single exe that runs from anywhere.

They are unsigned, so if SmartScreen warns you, choose **More info**, then **Run anyway**.

To update, press `F1` in jot to see your version and check for updates, then run the new installer.
It closes jot first, asks about unsaved changes and keeps your settings.

## Keys

Press `F1` in the app to see them all.

| Key | Action |
| --- | --- |
| `Ctrl+T`, `Ctrl+W` | New tab, close tab |
| `Ctrl+Tab`, `Alt+1` to `Alt+9` | Next tab, go to tab |
| `Ctrl+O`, `Ctrl+S`, `Ctrl+Shift+S` | Open, save, save as |
| `Ctrl+F`, `F3` | Find, next match |
| `Ctrl+Shift+F` | Focus mode |
| `Ctrl+Scroll`, `Ctrl+0` | Font size, reset |
| `Ctrl+Alt+Up`, `Ctrl+Alt+Down` | Opacity |
| `Alt+Z` | Word wrap |
| `Ctrl+Shift+M` | Markdown styling |

## Config

`%USERPROFILE%\.config\jot\config.toml` is created when you change a setting and reloaded when you edit it.
Set `JOT_CONFIG` to use another file.

```toml
font = "IosevkaTerm Nerd Font Mono"   # installed family name, or a path to a .ttf/.otf
font_size = 18.0
opacity = 0.92                        # 0.3 to 1.0
word_wrap = true
line_numbers = true
tab_bar = "auto"                      # auto (only with 2+ files), always, never
focus_column = 72.0                   # focus mode width in characters
```

## Build

Needs Rust (MSVC toolchain) and the Visual Studio Build Tools.

```powershell
cargo run --release -- notes.md todo.md
pwsh ./scripts/install.ps1   # builds, installs for your user, adds a Start Menu shortcut
```

`scripts/package.sh` builds the installer from `dist/jot.exe` with [NSIS](https://nsis.sourceforge.io).
`python scripts/make-icon.py` regenerates the logo and icons in `assets/`.

## Good to know

- Markdown styling is on for `.md` files and new documents, and off for files over 1 MB.
- Markdown markers are dimmed, not hidden.
- Expect about 225 MB of memory. Most of it is the GPU driver and renderer, not your text.
- jot is made for notes. Files of several megabytes open, but editing them feels slower.

Built with Rust and [egui](https://github.com/emilk/egui). [MIT](LICENSE) licensed.
