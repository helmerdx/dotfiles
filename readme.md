# My Dotfiles

A group of dotfiles for my daily development

## Requeriments

### macOS

- Version: Ventura or greater

You need to install Homebrew and Chezmoi first

#### Install Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

#### Install chezmoi

```bash
brew install chezmoi
```

### Ubuntu

- Version: 22.04 or greater

### Fedora

- Version: 38 or greater

## Steps

### Get chezmoi (except for macOS, use Brew) and install this config

```bash
sh -c "$(curl -fsLS chezmoi.io/get)" -- init --ssh --apply helmerdavila
```

```bash
# Only for macOS
chezmoi init --ssh --apply helmerdavila
```

## What's installing?

### Tools

- Chezmoi
- Zsh (Oh My Zsh)
- Starship prompt
- Tmux
- Neovim, Vim plug
- `~/.vimrc` file
- `~/.ideavimrc` file (used for Jetbrains)
- `~/.tmux.conf` file
- Terminal configs: Kitty, Ghostty, Alacritty
- mise (runtime version manager)
- Lazygit, Lazydocker
- Herdr

### Extras

- Ripgrep, fd, bat, eza, fzf, zoxide
- git-delta, diff-so-fancy
- Nerd Fonts (Caskaydia Cove, Fantasque Sans Mono, Fira Code, Intel One Mono, JetBrains Mono, Recursive Mono, Victor Mono)

## Treehouse

Treehouse manages reusable Git worktrees for parallel agent sessions. Its project configuration file, `treehouse.toml`, is ignored globally by `~/.config/git/gitignore_global`.

The `.gitconfig` in this repository already points Git at that global ignore file. Apply both files after installing or updating the dotfiles:

```bash
chezmoi apply ~/.gitconfig ~/.config/git/gitignore_global
git config --global --get core.excludesfile
```

To create a local Treehouse project configuration, run:

```bash
treehouse init
```

The generated `treehouse.toml` is intentionally ignored and remains local to the project.

## Global skills

Skillshare uses the existing `~/.agents/skills` collection as its source. Its configuration is managed in `private_dot_config/skillshare/config.yaml`; `brew bundle` installs the CLI. Codex, Warp, and Zed read the source directly. Other configured tools receive per-skill links in merge mode, which preserves their local skills. External source links, including TWG skills, remain managed by their existing installers.

```bash
skillshare status
skillshare sync --dry-run
skillshare sync
skillshare ui
```

For new skills, use `skillshare install <source>`, then `skillshare sync`. Run `skillshare update <name>` to update skills installed through Skillshare. Back up targets with `skillshare backup` before migrations or forced syncs. The source directory itself is not backed up by target backups.

Existing skills retain their current files and installer ownership; syncing links does not import their upstream tracking into Skillshare. Keep both installers' records in chezmoi:

| Installer | Live record | Repository source |
| --- | --- | --- |
| Skillshare | `~/.agents/skills/.metadata.json` | `dot_agents/skills/dot_metadata.json` |
| `npx skills` | `~/.agents/.skill-lock.json` | `dot_agents/dot_skill-lock.json` |

After installing, updating, moving, or removing skills with Skillshare, sync the targets and refresh the complete generated record:

```bash
skillshare sync -g
chezmoi re-add ~/.agents/skills/.metadata.json
```

After changing skills through `npx skills`, refresh its complete generated lock file:

```bash
chezmoi re-add ~/.agents/.skill-lock.json
```

On Omarchy, `chezmoi apply` restores missing global Codex skills from the repository lockfile using `npx skills`. Skills already present in `~/.agents/skills` are skipped.

Let each installer generate its records; preserve unrelated entries when saving them to chezmoi. Keep one installer responsible for updates and removals of each skill. Handing an existing skill over to Skillshare requires a backup and an explicit reinstall from its recorded source. Neither record contains the skill contents; back up custom skill files separately and restore or reinstall skill contents on a new machine.

## Herdr setup

After installing Herdr on a new computer, run the following to install the configured plugins and integrations:

```bash
herdrinstall
```

The function installs `levi-qiao/herdr-agent-quota` and all supported Herdr integrations listed by the CLI. It returns a failure status if any individual installation fails.

### Herdr desktop app

The desktop app has a separate configuration under `~/.config/herdr-app`. Its personal `helmer` layout is cloned from the shipped main layout, with Solarized light/dark themes, a purple accent, sounds, pane borders and gaps. Existing zoom, ligature, and contrast preferences are preserved. `~/.config/herdr-core/config.toml` selects login zsh for new terminals.

After applying these files on another machine, select the personal layout:

```bash
herdr-app do layout.switch --name helmer
```

The migrated shortcuts apply only in this layout, so other layouts retain their native shortcuts:

| Shortcut | Action |
| --- | --- |
| `Ctrl+Space`, then `c` | Name and create a tab |
| `Ctrl+Space`, then `1` through `9` | Select an agent in stable space/tab/pane order |
| Prefix then `Shift+1` through `Shift+9` | Select a tab |
| Prefix then `,` or `Shift+T` | Rename the current tab |
| `Cmd+1` through `Cmd+9` | Select an agent in stable space/tab/pane order |
| `Ctrl+Alt+[` / `Ctrl+Alt+]` | Previous / next tab |
| `Ctrl+Alt+Arrow` or `Ctrl+Alt+H/J/K/L` | Focus a pane |
| Prefix then `v` / `h` | Split right / down |
| Prefix then `r` | Resize with `h/j/k/l` or arrows; `Esc` or `Enter` finishes |
| Prefix then `Shift+H/J/K/L` | Swap panes |
| Prefix then `x` / `k` / `Shift+D` | Confirm closing a pane / tab / space |
| Prefix then `Shift+C` / `Shift+W` | Create / rename a space |
| Prefix then `Shift+P` / `Shift+N` | Previous / next space |
| Prefix then `z`, `w` or `g`, `b`, `q` | Zoom, picker, sidebar, close the window while terminals keep running |
| `Ctrl+Space` twice | Send a literal prefix to the focused terminal through `hc keys` |

The `helmer-keys` mod keeps the prefix open until a key is pressed or Escape cancels. Its button appears in the status bar. Agent numbers follow workspace order rather than the sidebar's dynamic priority sorting. `Cmd+T` also asks for a tab name; `Cmd+W` and `Cmd+Shift+W` confirm closing tabs and panes. Vim/Neovim configuration is unchanged, and plain `Ctrl+H/J/K/L` stays with terminal programs.

The desktop resize shortcut uses `pane.resize`, available in herdr-app 0.1.18. Some TUI settings have no desktop equivalent: copy mode (select text and use `Cmd+C`), delayed system notifications, the 50 MiB scrollback setting, and automatic restoration of agent conversations after a core restart. The desktop renderer currently has a fixed 10 MB / 10,000-line scrollback limit. New panes follow the focused folder; kept terminals recover as shells after a restart. The old TUI config and its sessions remain independent.

## Neovim plugins

On any change to `private_dot_config/nvim/lazy-lock.json`, the LazyVim extras, or a file under `nvim/lua/`, `chezmoi apply` installs missing plugins, restores shared versions from that lockfile, and removes plugins the active spec no longer declares. On Omarchy, Lazy keeps the active lockfile so it can also pin plugins declared by the local theme configuration.

- LazyVim extras live in `private_dot_config/nvim/modify_lazyvim.json`. chezmoi owns only the `extras` list there; LazyVim keeps managing `news` and `version`. Change extras in that file rather than with `:LazyExtras`, which chezmoi would revert.
- Theme plugins are declared in `nvim/lua/plugins/themes.lua` so every machine has the same set. The active theme is per machine: `colorscheme.lua` is created once and never overwritten.
- To update the shared pins, use a machine that applies the shared lockfile. Run `:Lazy update`, then `chezmoi re-add ~/.config/nvim/lazy-lock.json` and commit.

## Creating an ~/.nvimrc (Custom Neovim) and ~/.ovimrc (Custom Original Vim)

Chezmoi will create the file when you start it the first time. Make sure the content is nearly similar to the next file contents

### ~/.ovimrc

```vim
set guifont=CodeNewRomanNerdFontCompleteM-:h18
"set guifont=JetBrainsMonoNerdFontCompleteM-Regular:h18
"set guifont=FiraCodeNerdFontCompleteM-Retina:h18

# You can change the following between dark or light
set background=light

" Theme: OneHalfLight (Default | Light theme)
colorscheme onehalflight
let g:airline_theme='onehalflight'

" Theme: papercolor (Light theme)
" set background=light
" colorscheme PaperColor

" Theme: Embark (Dark Theme)
" colorscheme embark

" Theme: Sonokai (Dark Theme)
" let g:sonokai_style = 'atlantis'
" colorscheme sonokai

" Theme: Nightfly (Dark Theme)
" colorscheme nightfly

" Share clipboard with system (Mac)
set clipboard=unnamed
```

## Vim Shortcuts (Neovim, Vscode, Jetbrains)

| Shortcut | Description | Use in mode |
| --- | --- | --- |
| `j + j` | Exit from insert mode | Insert |
| `<leader> + -` | Split window horizontally | Normal |
| `<leader> + \|` | Split window vertically | Normal |
| `<C-k>` | Move to the window above | Normal |
| `<C-j>` | Move to the window below | Normal |
| `<C-h>` | Move to the window on the left | Normal |
| `<C-l>` | Move to the window on the right | Normal |
| `<leader> + <tab> + x` | Tab: Close | Normal |
| `<leader> + q + q` | Window: Close | Normal |
| `<leader> + :` | Execute / Search Command | Normal |
| `<C-[>` | Font Size: Decrease | Normal |
| `<C-]>` | Font Size: Increase | Normal |
| `<leader> + g + g` | Git: Focus | Normal |
| `<leader> + u + L` | Toggle relative line numbers | Normal |
| `<leader> + u + w` | Toggle wrap | Normal |
| `<leader> + z` | Toggle Zen mode | Normal |
| `[ + b` | Move to the previous tab / buffer | Normal |
| `] + b` | Move to the next tab / buffer | Normal |
| `H` | Move to the previous tab / buffer | Normal |
| `L` | Move to the next tab / buffer | Normal |
| `<leader> + f + f` | Search file | Normal |
| `<leader> + ,` | Recent files | Normal |
| `<leader> + /` | Search everywhere (Text) | Normal |
| `<leader> + w` | Save the file | Normal |
| `<leader> + W` | Save: No format (Vscode) | Normal |
| `<leader> + s + S` | Go to symbol (Workspace) | Normal |
| `<leader> + c + f` | Reformat the file | Normal |
| `<leader> + c + r` | Rename element | Normal |
| `<leader> + m + m` | Toggle bookmark: Jetbrains, Vscode (plugin) | Normal |
| `g + z + d` | Surround: Delete | Normal |
| `g + z + r` | Surround: Change / Replace | Normal |
| `g + z + a` | Surround: Add | Normal / Visual |
| `<leader> + s + b` | Search in File | Normal |
| `<leader> + s + s` | Go to symbol (File) | Normal |
| `<leader> + s + m` | Go to bookmark: Jetbrains, Vscode (plugin) | Normal |
| `[ + e` | Move to the previous error | Normal |
| `] + e` | Move to the next error | Normal |
| `s + 2 letters` | Move to next word beginning with | Normal |
| `S + 2 letters` | Move to previous word beginning with | Normal |
| `<leader> + e` | Toggle File Explorer | Normal |
| `<leader> + f + t` | Terminal: Open | Normal |
| `<leader> + t + r` | Test: Run nearest | Normal |
| `<leader> + t + l` | Test: Run last | Normal |
| `<leader> + t + c` | Test: Coverage last | Normal |
| `<leader> + d + b` | Breakpoint: Toggle | Normal |

## Tmux Shortcuts

> Prefix is `C-Space` (macOS / Linux) or `C-a` (WSL)

### Sessions

| Shortcut | Description |
| --- | --- |
| `prefix + $` | Rename session |
| `prefix + s` | List / switch sessions |
| `prefix + d` | Detach from session |
| `prefix + (` | Previous session |
| `prefix + )` | Next session |

### Windows

| Shortcut | Description |
| --- | --- |
| `prefix + c` | New window |
| `prefix + ,` | Rename window |
| `prefix + w` | List / switch windows |
| `prefix + n` | Next window |
| `prefix + p` | Previous window |
| `prefix + 0-9` | Select window by number |
| `prefix + &` | Kill window |
| `prefix + f` | Find window by name |

### Panes

| Shortcut | Description |
| --- | --- |
| `prefix + \|` | Split pane vertically (current path) |
| `prefix + -` | Split pane horizontally (current path) |
| `prefix + x` | Kill pane (no confirmation) |
| `prefix + z` | Zoom / unzoom pane |
| `prefix + q` | Show pane numbers |
| `prefix + o` | Next pane |
| `prefix + ;` | Last active pane |
| `prefix + !` | Break pane into its own window |
| `prefix + {` | Swap pane with previous |
| `prefix + }` | Swap pane with next |
| `prefix + <` | Swap pane up |
| `prefix + >` | Swap pane down |
| `prefix + Space` | Cycle through layouts |

### Pane Resizing

| Shortcut | Description |
| --- | --- |
| `prefix + H` | Resize pane left 5 |
| `prefix + J` | Resize pane down 5 |
| `prefix + K` | Resize pane up 5 |
| `prefix + L` | Resize pane right 5 |

### Navigation (vim-tmux-navigator)

| Shortcut | Description |
| --- | --- |
| `C-h` | Move to pane left |
| `C-j` | Move to pane below |
| `C-k` | Move to pane above |
| `C-l` | Move to pane right |
| `C-\` | Move to last active pane |

### Copy Mode

| Shortcut | Description |
| --- | --- |
| `prefix + v` | Enter copy mode |
| `prefix + [` | Enter copy mode (default) |
| `prefix + ]` | Paste |
| `v` | Begin selection |
| `C-v` | Toggle rectangle selection |
| `y` | Copy selection and exit |
| `H` | Jump to start of line |
| `L` | Jump to end of line |
| `Escape` | Cancel / exit copy mode |

### Copy Mode — tmux-yank

| Shortcut | Description |
| --- | --- |
| `y` | Copy selection to system clipboard |
| `Y` | Copy current line to system clipboard |
| `D` | Copy from cursor to end of line |

### Copy Mode — tmux-open

| Shortcut | Description |
| --- | --- |
| `o` | Open selection with default app / browser |
| `C-o` | Open selection in `$EDITOR` |
| `S` | Search selection with web browser |

### Plugins

| Shortcut | Description |
| --- | --- |
| `prefix + F` | tmux-fzf: fuzzy find sessions, windows, panes, commands |
| `prefix + Space` | tmux-thumbs: hint-based yank for any visible text |
| `prefix + C-s` | tmux-resurrect: save session |
| `prefix + C-r` | tmux-resurrect: restore session |

### Misc

| Shortcut | Description |
| --- | --- |
| `prefix + r` | Reload tmux config |
| `prefix + C-l` | Send `Ctrl-L` (clear screen) to pane |
| `prefix + :` | Open command prompt |
| `prefix + ?` | List all keybindings |
| `prefix + t` | Show clock |
