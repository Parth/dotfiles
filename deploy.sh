#!/bin/sh
set -eu

usage() {
    cat <<'HELP'
Usage: ./deploy.sh [--dry-run] [--links-only] [--tmux]

Install Vim and Zsh settings, vim-plug plugins, and Oh My Zsh.
  --dry-run     Show the changes without writing files or using the network.
  --links-only  Link the settings without downloading plugins.
  --tmux        Also link the tmux settings.
HELP
}

dry_run=false
links_only=false
with_tmux=false

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run) dry_run=true ;;
        --links-only) links_only=true ;;
        --tmux) with_tmux=true ;;
        -h|--help) usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

: "${HOME:?Set HOME before running deploy.sh}"
repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
zsh_dir=${ZDOTDIR:-"$HOME"}
data_dir=${XDG_DATA_HOME:-"$HOME/.local/share"}
oh_my_zsh=zsh/plugins/oh-my-zsh
backup_dir=

path_exists() {
    [ -e "$1" ] || [ -L "$1" ]
}

install_link() {
    source_file=$1
    target_file=$2
    saved_file=

    if [ -L "$target_file" ] && [ "$(readlink "$target_file")" = "$source_file" ]; then
        printf 'Already linked: %s\n' "$target_file"
        return
    fi

    if "$dry_run"; then
        if path_exists "$target_file"; then
            printf 'Would back up: %s\n' "$target_file"
        fi
        printf 'Would link: %s -> %s\n' "$target_file" "$source_file"
        return
    fi

    if path_exists "$target_file"; then
        if [ -z "$backup_dir" ]; then
            backup_dir=$(mktemp -d "$HOME/.dotfiles-backup.XXXXXXXX")
        fi
        saved_file=$backup_dir/${target_file##*/}
        mv -- "$target_file" "$saved_file"
        printf 'Backed up: %s\n' "$saved_file"
    fi

    if ln -s -- "$source_file" "$target_file"; then
        printf 'Linked: %s -> %s\n' "$target_file" "$source_file"
    else
        if [ -n "$saved_file" ] && ! path_exists "$target_file"; then
            mv -- "$saved_file" "$target_file"
        fi
        return 1
    fi
}

install_plugins() {
    if "$dry_run"; then
        printf 'Would set up Oh My Zsh submodule: %s/%s\n' "$repo_dir" "$oh_my_zsh"
        printf 'Would install Vim plugins: %s\n' "$data_dir/vim/plugged"
    else
        git -C "$repo_dir" submodule sync -- "$oh_my_zsh" || return 1
        git -C "$repo_dir" submodule update --init --checkout -- "$oh_my_zsh" || return 1
        printf 'Installing Vim plugins: %s\n' "$data_dir/vim/plugged"
        vim -Nu NONE -i NONE -n -es -S "$repo_dir/vim/install-plugins.vim"
    fi
}

if ! "$dry_run"; then
    if ! "$links_only"; then
        for program in git vim zsh; do
            if ! command -v "$program" >/dev/null 2>&1; then
                printf 'Install %s and rerun ./deploy.sh.\n' "$program" >&2
                exit 1
            fi
        done
    fi

    lock_dir=$HOME/.dotfiles-install.lock
    if ! mkdir -- "$lock_dir"; then
        printf 'Could not start the install using lock directory %s.\n' "$lock_dir" >&2
        exit 1
    fi
    trap 'rmdir -- "$lock_dir"' 0
    trap 'exit 1' HUP INT TERM
fi

if ! "$links_only"; then
    if ! install_plugins; then
        printf 'Plugin setup failed. Fix the issue and rerun ./deploy.sh.\n' >&2
        exit 1
    fi
fi

if ! "$dry_run"; then
    mkdir -p -- "$zsh_dir"
fi
install_link "$repo_dir/vim/vimrc" "$HOME/.vimrc"
install_link "$repo_dir/zsh/.zshrc" "$zsh_dir/.zshrc"
if "$with_tmux"; then
    install_link "$repo_dir/tmux/tmux.conf" "$HOME/.tmux.conf"
fi
