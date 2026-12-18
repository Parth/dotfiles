# Dotfiles

Vim and Zsh settings for macOS and Linux, with an optional tmux config. Based on [Parth/dotfiles](https://github.com/Parth/dotfiles).

## Install

You need Git, Zsh, and Vim 8.2 or newer. Install [fzf](https://github.com/junegunn/fzf) 0.54 or later for Vim file search and [ripgrep](https://github.com/BurntSushi/ripgrep) for `:Rg`. VimTeX uses `latexmk` to build LaTeX documents.

```sh
git clone https://github.com/FelixStau/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./deploy.sh --dry-run
./deploy.sh
```

The installer links `~/.vimrc` and `${ZDOTDIR:-$HOME}/.zshrc` to the checkout. It checks out the pinned Oh My Zsh submodule and downloads the Vim plugins under `${XDG_DATA_HOME:-$HOME/.local/share}/vim/plugged`. Keep the checkout in place so the links keep working.

| Option | Effect |
| --- | --- |
| `--dry-run` | Preview the changes. |
| `--links-only` | Set up the links offline. Vim and Zsh can start before plugins are installed. |
| `--tmux` | Also link `~/.tmux.conf`. |

For a quick check, run `zsh` and open Vim. System packages and the login shell are managed by your OS.

## Settings

- **Vim** uses vim-plug, fzf, NERDTree, a.vim, VimTeX, and csv.vim. Vim 9.2 and newer use current VimTeX. Vim 9.1 uses v2.18, and earlier versions use v2.15.
- **Zsh** uses the Robby Russell theme and the Git and Docker plugins. Add machine settings to `${ZDOTDIR:-$HOME}/.zshrc.local`. It loads before Oh My Zsh, so you can set aliases, paths, or add plugins such as `plugins+=(ssh-agent)`. Put SSH key names and OS-specific paths there.
- **Vim overrides** go in `~/.vimrc.local`, which loads after the shared config.
- **tmux** uses `Ctrl-a` as its prefix, enables the mouse, and uses Vi keys in copy mode.

| Vim shortcut | Action |
| --- | --- |
| `;` | Find files from the Git root, or the current directory outside a repo. |
| `Ctrl-g` | Search file contents with ripgrep. |
| `Ctrl-o` | Toggle NERDTree. |
| `Ctrl-e` | Switch between C/C++ source and header files. |

## Update or restore

After pulling updates, run `git submodule update --init --checkout` to match the Oh My Zsh version in the repo. Use `:PlugUpdate` in Vim to update the Vim plugins.

If an existing file, directory, or link is in the way, the installer moves it into a new `~/.dotfiles-backup.*` folder and prints its path. To restore it, remove the new link and move the saved entry back to its original location. Earlier installs may also have linked `~/.vim` and `~/.zsh` to the old checkout. The new installer only manages the startup files listed above. Copy any old machine settings you still need into the local override files.
