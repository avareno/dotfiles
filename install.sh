#!/usr/bin/env bash
# Sets up a machine from this repo: installs the apps, links the configs,
# installs fonts, enables services. Safe to run again: finished work is skipped.
# pacman, yay and sudo ask before changing the system, as usual.
#
#   ./install.sh                 everything
#   ./install.sh link fonts      only these steps
#   ./install.sh --dry-run       show what would happen, change nothing
#   ./install.sh --hardware      also packages/hardware.txt (same laptop only)
#
# Steps: packages aur link fonts shell services sdks nvim
set -uo pipefail

REPO="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
ALL_STEPS=(packages aur link fonts shell services sdks nvim)
SERVICES=(NetworkManager bluetooth ckb-next-daemon docker firewalld libvirtd
          ollama power-profiles-daemon tailscaled)
DRY=0 HARDWARE=0 STEPS=() FAILED=()

say()  { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
fail() { printf '\033[1;31m    failed: %s\033[0m\n' "$*" >&2; FAILED+=("$*"); }
run()  { if ((DRY)); then info "would run: $*"; else "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }
ask()  { ((DRY)) && return 0; local a; read -rp "    $1 [y/N] " a; [[ $a == [yY]* ]]; }
# Package names from a list file, without comments and blank lines
list() { sed -e 's/#.*//' -e 's/[[:space:]]//g' -e '/^$/d' "$REPO/packages/$1.txt"; }

step_packages() {
    local files=(core apps) f p wanted=() missing=() todo=()
    ((HARDWARE)) && files+=(hardware)
    for f in "${files[@]}"; do
        while read -r p; do wanted+=("$p"); done < <(list "$f")
    done

    local -A available=()
    while read -r p; do available[$p]=1; done < <(pacman -Slq)
    for p in "${wanted[@]}"; do
        if pacman -Qq "$p" >/dev/null 2>&1; then continue
        elif [[ ${available[$p]:-} ]]; then todo+=("$p")
        else missing+=("$p"); fi
    done
    ((${#missing[@]})) && fail "not in the enabled repos: ${missing[*]}"
    ((${#todo[@]})) || { info "all installed"; return; }
    # -yu too: Arch does not support installing without upgrading
    run sudo pacman -Syu --needed "${todo[@]}" || fail "installing packages"
}

step_aur() {
    local p todo=()
    while read -r p; do
        pacman -Qq "$p" >/dev/null 2>&1 || todo+=("$p")
    done < <(list aur)
    ((${#todo[@]})) || { info "all installed"; return; }
    if ! have yay; then
        fail "yay is missing, install it (https://github.com/Jguer/yay) and run: ./install.sh aur"
        return
    fi
    run yay -S --needed "${todo[@]}" || fail "installing AUR packages"
}

# Moves aside whatever stands where a repo file has to be linked
backup_conflicts() {
    local backup rel path part sub parts
    backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
    while IFS= read -r -d '' rel; do
        path=$HOME sub=
        IFS=/ read -ra parts <<<"$rel"
        for part in "${parts[@]}"; do
            path+=/$part sub+=${sub:+/}$part
            if [[ -L $path ]]; then
                # Already linked into the repo
                [[ $(readlink -m "$path") == "$REPO"/* ]] && break
            elif [[ ! -e $path ]]; then break
            elif [[ -d $path && -d $REPO/$sub ]]; then continue
            fi
            info "backing up $path to $backup"
            run mkdir -p "$(dirname "$backup/$sub")"
            run mv "$path" "$backup/$sub" || return 1
            break
        done
    done < <(cd "$REPO" && find . -mindepth 1 \
        \( -path ./.git -o -path ./images -o -path ./fonts -o -path ./packages \) -prune \
        -o ! -type d ! -path ./install.sh ! -path ./.stow-local-ignore -printf '%P\0')
}

step_link() {
    if ! have stow; then
        ((DRY)) && { info "stow is missing, the packages step installs it"; return; }
        fail "stow is not installed, run the packages step first"
        return
    fi
    # Must be a real directory, or stow links all of ~/.config into the repo
    run mkdir -p "$HOME/.config"
    backup_conflicts || { fail "backing up existing configs"; return; }
    run stow -d "$REPO" -t "$HOME" . || { fail "linking configs"; return; }
    [[ -e $HOME/.zshrc.local ]] ||
        info "note: put machine secrets such as HF_TOKEN in ~/.zshrc.local (chmod 600)"
    [[ $REPO == /home/avareno/configuration ]] ||
        info "note: hyprpaper, qt5ct, qt6ct and hyprland.lua expect /home/avareno/configuration"
}

step_fonts() {
    local dir="$HOME/.local/share/fonts/FiraCodeNerdFont"
    run mkdir -p "$dir"
    run cp -u "$REPO"/fonts/*.ttf "$dir/" || { fail "copying fonts"; return; }
    if have fc-cache; then run fc-cache "$dir"; fi
}

step_shell() {
    [[ $(getent passwd "$(id -un)" | cut -d: -f7) == */zsh ]] && { info "already zsh"; return; }
    have zsh || { ((DRY)) || fail "zsh is not installed"; return; }
    run chsh -s "$(command -v zsh)" || fail "changing the login shell"
}

step_services() {
    local s units=()
    for s in "${SERVICES[@]}"; do
        systemctl cat "$s.service" >/dev/null 2>&1 || { info "$s: not installed"; continue; }
        systemctl is-enabled -q "$s.service" || units+=("$s.service")
    done
    # Login screen, only when no other one is set up
    [[ ! -e /etc/systemd/system/display-manager.service ]] &&
        systemctl cat sddm.service >/dev/null 2>&1 && units+=(sddm.service)
    ((${#units[@]})) || { info "nothing to enable"; return; }
    info "to enable at boot: ${units[*]}"
    ask "Enable them?" || { info "skipped"; return; }
    run sudo systemctl enable "${units[@]}" || fail "enabling services"
}

# Tools .zshrc expects in $HOME that pacman does not provide
step_sdks() {
    if [[ -d $HOME/flutter ]]; then info "flutter: already there"
    else
        run git clone -b stable https://github.com/flutter/flutter.git "$HOME/flutter" || fail "flutter"
    fi
    [[ -d $HOME/.sdkman ]] || info "sdkman: install it yourself, see https://sdkman.io/install"
    [[ -d $HOME/miniconda3 ]] ||
        info "miniconda: install it yourself, see https://docs.anaconda.com/miniconda/"
}

step_nvim() {
    [[ -d ${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy ]] && { info "plugins already there"; return; }
    have nvim || { ((DRY)) || fail "nvim is not installed"; return; }
    # Versions pinned in lazy-lock.json
    run nvim --headless "+Lazy! restore" +qa || fail "nvim plugins"
}

while (($#)); do
    case $1 in
        -n|--dry-run) DRY=1 ;;
        --hardware) HARDWARE=1 ;;
        -h|--help) sed -n '2,/^set /{/^set /d;s/^# \{0,1\}//;p}' "$0"; exit ;;
        *) if [[ " ${ALL_STEPS[*]} " == *" $1 "* ]]; then STEPS+=("$1")
           else echo "unknown option or step: $1 (steps: ${ALL_STEPS[*]})" >&2; exit 2; fi ;;
    esac
    shift
done
((${#STEPS[@]})) || STEPS=("${ALL_STEPS[@]}")

((EUID)) || { echo "run it as your user, not root" >&2; exit 1; }
have pacman || { echo "this script needs Arch Linux or EndeavourOS (pacman)" >&2; exit 1; }

for s in "${STEPS[@]}"; do say "$s"; "step_$s"; done

if ((${#FAILED[@]})); then
    say "Finished with ${#FAILED[@]} problem(s)"
    for f in "${FAILED[@]}"; do info "- $f"; done
    exit 1
fi
say "Done"
((DRY)) || info "Log out and back in to pick up the shell, services and Hyprland."
