# dotfiles

Neovim + Rex (or tmux) config. Designed to feel like one unified tool.

## Rex

[Rex](https://www.superlogical.com/rex) config lives in `rex/init.lua` and links to `~/.config/rex`. Reload it with `rex config reload`. No prefix key: `alt` is left to AeroSpace.

| Key | Action |
|-----|--------|
| `Ctrl+h/j/k/l` | Move between panes (and neovim splits) |
| `Cmd+Shift+h/l` | Prev / next tab |
| `Cmd+1-9` | Jump to tab (Rex default) |
| `Cmd+Shift+j/k` | Next / prev session |
| `Cmd+d` / `Cmd+Shift+d` | Split right / down (Rex default) |
| `Cmd+Shift+Enter` | Zoom pane (Rex default) |
| `Cmd+k` / `Cmd+p` | Switch session / go to anything (Rex default) |

Inside Rex, zsh skips the tmux auto-attach.

### Agent recovery

[Rexume](https://github.com/Entwining/rexume) reopens supported agent conversations in the panes Rex restores after a server restart. The Mac Brewfile installs Rexume, and `./mac/bootstrap.sh` runs `rexume install` after linking the config when the Rex CLI is on `PATH`. If Rex or another supported agent is installed later, rerun `rexume install`.

The installer generates agent hooks, extensions and a background service on each machine. These files stay outside Git, along with session data in `~/.local/state/rexume/`. The generated LaunchAgent includes the local `PATH`, so do not copy it into this repo.

In Codex, open `/hooks` and approve `rexume report codex`. In Pi, run `/reload` to load the extension in an existing session. Reopen existing Claude sessions to register them. Check the setup with `rexume status`; checking does not restart Rex.

## tmux

Prefix is `C-Space` (Ctrl+Space).

### Bootstrap

Install tmux plugins (including TPM + tmux-resurrect):

```sh
~/.config/tmux/bootstrap.sh
```

### Session restore

| Key | Action |
|-----|--------|
| `C-Space s` or `C-Space S` | Save tmux session with tmux-resurrect |
| `C-Space r` or `C-Space R` | Restore tmux session with tmux-resurrect |

`tmux-continuum` is also enabled, so tmux auto-saves every 5 minutes and restores the last saved session when tmux starts.

| Key | Action |
|-----|--------|
| `C-Space r` | Reload tmux config |
| `C-Space \|` | Split horizontal |
| `C-Space -` | Split vertical |
| `C-Space t` | New window |
| `C-Space h/l` | Prev / next window (repeatable: `C-Space l l l`) |
| `C-Space n/p` | Next/prev window |
| `C-Space 1-9` | Jump directly to window number |
| `C-Space H/J/K/L` | Resize pane |
| `C-Space b` | Toggle status bar |
| `C-Space Escape` | Enter copy mode (vi keys, `v` select, `y` yank) |
| `C-Space C-l` | Clear terminal (since Ctrl+L is navigation) |
| `C-Space Space` | Cycle through layouts |
| `C-Space z` | Zoom/unzoom current pane |
| `C-Space =` | Balance panes (tiled) |
| `C-Space M-1` | Main-vertical (big left, stacked right) |
| `C-Space M-2` | Main-horizontal (big top, stacked bottom) |
| `C-Space M-3` | Tiled (equal grid) |
| `C-Space M-4` | Equal columns |
| `C-Space M-5` | Equal rows |

## macOS window management

AeroSpace and SketchyBar live under `mac/` and link into `~/.config`. Run `./mac/bootstrap.sh`, then launch AeroSpace once and grant Accessibility permission.

| Key | Action |
|-----|--------|
| `Alt-h/j/k/l` | Focus |
| `Alt-Shift-h/j/k/l` | Move window |
| `Ctrl-Alt-h/j/k/l` | Resize |
| `Alt-1..5` | Workspace |
| `Alt-Shift-1..5` | Move window to workspace |
| `Alt-Enter` | Ghostty |
| `Alt-Space` | Float/tiling |
| `Alt-Shift-q` | Close focused window |
| `Alt-f` / `Alt-b` / `Alt-r` | Fullscreen / balance / reload |
| `Alt-Shift-Left/Right` | Move workspace to monitor |

Mouse follows keyboard focus. For meetings, keep the laptop display arranged to the right in macOS Settings -> Displays. Workspaces are intentionally not pinned to monitors, so clamshell and open-laptop mode both stay flexible.

SketchyBar is intentionally minimal: five workspaces and date/time.

## Themes

One command switches Ghostty, Rex, Neovim, SketchyBar, the window border and the wallpaper together:

```sh
theme                    # list themes, * marks the active one
theme nordic             # winter: Nordic (dark only)
theme gruvbox-material   # fall: Gruvbox Material (follows light/dark)
```

Each theme is a folder in `themes/` with `theme.sh` (theme names, bar and border colors, wallpaper path) and `nvim.lua`. The pick is the gitignored `themes/current` symlink plus `ghostty/theme.conf`, so switching never touches tracked files. To add a theme, copy a folder, change the values, and drop its Ghostty theme file in `ghostty/themes/`.

- Rex is switched through its remote actions. Turn on Settings > General > Remote Control in Rex.
- Running Neovims repaint right away. Open Ghostty windows need `cmd+shift+,`.
- Wallpapers live outside the repo, in `~/Pictures/Wallpapers/<theme>/`.
- The focused-window border is [JankyBorders](https://github.com/FelixKratz/JankyBorders) (`brew services start borders`, config in `mac/borders/bordersrc`).

## Navigation (Rex/tmux + neovim)

`Ctrl+h/j/k/l` moves seamlessly between neovim splits and Rex or tmux panes (`nvim/lua/config/plugins/tmux-nav.lua` picks whichever you're in). No prefix needed. If you're in neovim with two splits and a tmux pane to the right, `Ctrl+l` goes from neovim split -> neovim split -> tmux pane automatically.

Since `Ctrl+L` is taken by navigation, use `C-Space C-l` to clear the terminal instead.

Window labels in the tmux status bar are centered and show:
- window number
- current directory basename

The current pane's git branch is shown separately on the bottom right when available.

## Neovim

Leader is `Space`.

Run `make -C ~/.dots/nvim nvim` after linking/bootstrap. That now also ensures the `difft` CLI from `difftastic` is installed via Homebrew when available.

Useful review commands:
- `:PRReview` — GitHub-style review against the detected base branch
- `:PRReview main` — GitHub-style review against `main`/`origin/main`
- `:PRReviewDifftastic` — structural review via `difft`
- `:PRReviewClose` — close the current diff/review

AI completion setup:
- `:CursortabProvider zeta-2` — local next-edit completion via llama.cpp on `127.0.0.1:8000`
- `:CursortabProvider inline` — lighter local fallback for smaller models
- `:CursortabBuild` — rebuild the Go daemon after plugin updates
- Shell helpers: `ct-zeta2`, `ct-qwen`

### Files & Search

| Key | Action |
|-----|--------|
| `<leader>ff` | Find files |
| `<leader>fg` | Live grep |
| `<leader>fb` | Buffers |
| `<leader>fr` | Resume last picker |
| `<leader>fp` | Find files (current package - auto-detected) |
| `<leader>fP` | Grep (current package) |
| `<leader>fd` | Find files in subdirectory (prompts for path) |
| `<leader>fs` | Document symbols |
| `<leader>fS` | Workspace symbols |

### Explorer

| Key | Action |
|-----|--------|
| `<leader>e` | Toggle file explorer |
| `<leader>o` | Reveal current file in explorer |

### Buffers

| Key | Action |
|-----|--------|
| `Tab` / `S-Tab` | Next / previous buffer |
| `<leader>1-9` | Jump to buffer N |
| `<leader>bd` | Delete buffer |
| `<leader>bD` | Delete all buffers |

### Git

| Key | Action |
|-----|--------|
| `<leader>gg` | Lazygit |
| `<leader>gd` | Diff open (working changes) |
| `<leader>gm` | Review current branch vs `main`/`origin/main` |
| `<leader>gp` | Review current branch like a PR (auto-detect base branch) |
| `<leader>gt` | Structural PR review with difftastic |
| `<leader>gf` | Toggle changed files in review |
| `<leader>gr` | Refresh review |
| `<leader>gc` | Close diff/review |
| `<leader>gB` | Open file on GitHub |

### Session

| Key | Action |
|-----|--------|
| `<leader>qs` | Restore session (current dir) |
| `<leader>qS` | Select session |
| `<leader>qd` | Stop auto-saving session |

Sessions auto-save on exit and auto-restore when you open `nvim` with no arguments.

### LSP Navigation

| Key | Action |
|-----|--------|
| `gd` | Go to definition (snacks picker) |
| `gr` | References (snacks picker) |
| `gi` | Implementation (snacks picker) |
| `gy` | Type definition (snacks picker) |
| `gD` | Declaration |
| `K` | Hover docs |
| `<leader>rn` | Rename symbol |
| `<leader>ca` | Code action |
| `[d` / `]d` | Prev / next diagnostic |
| `<leader>dd` | All diagnostics (snacks picker) |

### Flash (in-file teleport)

| Key | Action |
|-----|--------|
| `s` | Flash jump - type 2 chars, pick a label, teleport |
| `S` | Flash treesitter - select treesitter nodes |

### General

| Key | Action |
|-----|--------|
| `jk` or `kj` | Escape (insert mode) |
| `<leader>w` | Write file |
| `<leader>f` | Format file |
| `<leader>;` | Floating terminal |

## Monorepo Tips

- `<leader>fp` auto-detects the nearest package (by `package.json`, `Cargo.toml`, `pyproject.toml`, `go.mod`, `mix.exs`) and scopes file search there
- `<leader>fP` does the same but for grep
- `<leader>fd` lets you manually type a subdir path for one-off searches
- `<leader>ff` / `<leader>fg` always search from the git root

## Plugins

snacks.nvim, persistence.nvim, nvim-tmux-navigation, diffview.nvim, difftastic.nvim, which-key.nvim, tokyonight.nvim, gruvbox-material.nvim, nordic.nvim, nvim-treesitter, nvim-lint, nvim-web-devicons, plenary.nvim, flash.nvim

## Pi

Tracked Pi files live under `pi/agent/` and only include non-sensitive configuration and extensions:

- `pi/agent/settings.json`
- `pi/agent/mcp.json` (shared MCP servers only)
- `pi/agent/extensions/gondolin/`

Excluded from the repo:

- `~/.pi/agent/auth.json`
- `pi/agent/mcp.local.json`: MCP servers with org- or machine-specific settings, such as OAuth client IDs. `./link.sh` merges it with `pi/agent/mcp.json` into `~/.pi/agent/mcp.json`, so edit these two and rerun `./link.sh` instead of editing the generated file.
- `~/.pi/agent/mcp-oauth/`
- `~/.pi/agent/sessions/`

### Bootstrap

The easiest setup path is:

```sh
cd ~/.dots
./bootstrap
```

That links the tracked config and syncs the Pi packages declared in `pi/agent/settings.json`.

If you only want the Pi packages:

```sh
cd ~/.dots
./pi/bootstrap.sh
```

### Link config

`./link.sh` links the tracked Pi config files into `~/.pi/agent/` and, when `pi` + `node` are available, also runs `pi/bootstrap.sh` so package installs stay in sync automatically.
