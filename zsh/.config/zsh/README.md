# Zsh dotfiles

## Deploy with Stow

From the Dotfiles repository root, preview and deploy the `zsh` package:

```sh
stow --no-folding -n -v -t "$HOME" zsh
stow --no-folding -v -t "$HOME" zsh
zsh -ic 'printf "%s\n" "$ZDOTDIR"'
```

If Stow reports an existing `~/.zshenv` or a conflicting configuration file,
review and back it up or merge its contents before retrying. An existing
`~/.zprofile` or `~/.zshrc` stops being read once `ZDOTDIR` changes. Move any
settings you still need to the corresponding active startup file or the shared
environment file below.

Stow deploys to `~/.config/zsh`. The `--no-folding` option keeps new
configuration directories as real directories. If you explicitly deploy an alternate copy to
`$XDG_CONFIG_HOME/zsh`, a shell that starts through `~/.zshenv` prefers that copy.
Test from a fresh shell or unset an inherited `ZDOTDIR` when switching copies.

Zsh creates its history and completion directories under `XDG_STATE_HOME` and
`XDG_CACHE_HOME` as needed. If a path is occupied or unwritable, check the path
reported at startup. The shell keeps history in memory or runs completion
without a cache until the corresponding path is usable.

## Shared environment with Bash

Put shell-neutral exports in `~/.config/shell/env.sh` (or
`$XDG_CONFIG_HOME/shell/env.sh`). Create the `shell` directory if needed.
Move the exports you want to share from your existing Bash startup file into
that file, leaving Bash aliases, functions and completion in Bash. For example:

```sh
export MY_TOOL_HOME="$HOME/.local/share/my-tool"
```

Add this to `~/.bashrc`, above any early return if Bash scripts that explicitly
source that file also need the exports:

```sh
if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/shell/env.sh" ] &&
   [ -r "${XDG_CONFIG_HOME:-$HOME/.config}/shell/env.sh" ]; then
  . "${XDG_CONFIG_HOME:-$HOME/.config}/shell/env.sh"
elif [ -f "$HOME/.config/shell/env.sh" ] && [ -r "$HOME/.config/shell/env.sh" ]; then
  . "$HOME/.config/shell/env.sh"
fi
```

If your Bash login profile does not already source `~/.bashrc`, add the same
loader to that profile or have it source `~/.bashrc`. Zsh reads the shared file
from `.zshenv`, including for `zsh -c`. Keep the file outside version control. If your existing `~/.config` is a symlink
into the repository, put the shared file under a separate `XDG_CONFIG_HOME`.

## Optional tools

Install tools through your package manager as needed. The startup messages
name the missing tool and the feature it enables.

| Tool | Feature |
| --- | --- |
| `eza`, `bat`, `ripgrep`, `neovim` | Enhanced listings, file viewing, search and editing |
| `fzf`, `fd` | Fuzzy search and a faster file picker. Use a build of fzf that supports `fzf --zsh` |
| `zoxide`, `starship`, `fnm` | Directory navigation, custom prompt and Node version switching |
| `git` | Install and update Zsh plugins |
| `yazi`, `lf` | File-manager wrappers |

The configuration recognizes `batcat` and `fdfind` on Debian and Ubuntu. Existing
editor and pager environment settings take precedence. On macOS, standard
Homebrew installations are detected for both login and non-login Zsh. Use the
shared environment file for a custom Homebrew location or other machine-specific
PATH entries.

## Plugins

Install missing plugins when you are online:

```sh
zplugin-install
```

Restart Zsh to load newly installed plugins. New downloads go to
`$XDG_DATA_HOME/zsh/plugins` (overridable with `ZPLUGINDIR`). Existing
`$ZDOTDIR/plugins` installations are also loaded. To update installed plugins:

```sh
zplugin-update
```

## Keybindings

| Key | Action |
|-----|--------|
| `Ctrl+R` | Fuzzy history search (fzf) |
| `Ctrl+T` | Fuzzy file search including hidden files (fzf + fd) |
| `Ctrl+F` | Fuzzy file search excluding hidden files (fzf + fd) |
| `Ctrl+→` | Move forward one word |
| `Ctrl+←` | Move backward one word |
| `↑` / `↓` | History search by prefix |
| `Ctrl+\` | Toggle autosuggestions |

## Starship Configuration

Zsh initializes Starship when the command is available. Deploy the separate
`starship` package from the Dotfiles repository root to use the shared
`~/.config/starship.toml` configuration:

```sh
stow --no-folding -v -t "$HOME" starship
```

If an existing terminal still has `STARSHIP_CONFIG` pointing to
`~/.config/zsh/starship.toml` from an older configuration, run
`unset STARSHIP_CONFIG` and start a new Zsh session. Custom
`STARSHIP_CONFIG` values still take precedence.
