#!/usr/bin/env bash
# ============================================================
#  RATUL OS BD  —  Terminal Banner Installer
#  Author   : Ratul Hossain
#  Project  : RATUL OS BD
#  Country  : Bangladesh 🇧🇩
#  Website  : https://www.ratulhossain.cyou
#  Blog     : https://ratulhossainbd.blogspot.com
#  YouTube  : https://www.youtube.com/@ratulhossainbd01
#  Facebook : https://www.facebook.com/ratulhossainbd3929
#  Credit   : Based on the CODEX banner by DX-CODEX
# ============================================================

if [ -z "${BASH_VERSION:-}" ] || [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
    echo "Please run with bash 4+:  bash install.sh"; exit 1
fi

# ---------- colors ----------
r=$'\033[1;91m'; g=$'\033[1;92m'; y=$'\033[1;93m'
c=$'\033[1;96m'; n=$'\033[0m'
BG_G=$'\033[48;5;29m'; BG_R=$'\033[48;5;196m'

ok()   { printf '%s[+]%s %s\n' "$g" "$n" "$*"; }
warn() { printf '%s[!]%s %s\n' "$y" "$n" "$*"; }
die()  { printf '%s[×]%s %s\n' "$r" "$n" "$*" >&2; exit 1; }

# ---------- platform ----------
IS_TERMUX=0
[[ -n "${TERMUX_VERSION:-}" || "${PREFIX:-}" == *com.termux* ]] && IS_TERMUX=1

command -v apt-get >/dev/null 2>&1 || die "Only Termux / Debian / Ubuntu / Kali are supported."
[[ -t 0 && -t 1 ]] || die "Run this in an interactive terminal:  bash install.sh"

SUDO=()
if (( IS_TERMUX )); then
    BIN="$PREFIX/bin"
else
    BIN="/usr/local/bin"
    if (( EUID != 0 )); then
        command -v sudo >/dev/null 2>&1 || die "Run as root or install sudo."
        SUDO=(sudo)
    fi
fi

# ---------- source files (checked before anything changes) ----------
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
if [[ -d "$SCRIPT_DIR/files" ]]; then SRC="$SCRIPT_DIR"; else SRC="$HOME/CODEX"; fi

HOME_TOOLS=(uninstall codex bname dev update help)
BIN_TOOLS=(chat codecat simu code)
NEEDED=("${HOME_TOOLS[@]}" "${BIN_TOOLS[@]}" .zshrc .codex.zsh-theme
        font.ttf art/art1 art/art2)
(( IS_TERMUX )) && NEEDED+=(colors.properties)

missing=()
for f in "${NEEDED[@]}"; do
    [[ -f "$SRC/files/$f" ]] || missing+=("$f")
done
(( ${#missing[@]} == 0 )) || die "Missing in $SRC/files: ${missing[*]}"

LOG=$(mktemp) || die "Cannot create a temp file."
FAILED=()
cleanup() { tput cnorm 2>/dev/null; rm -f "$LOG"; }
trap cleanup EXIT
trap 'echo; warn "Cancelled."; exit 130' INT
trap 'exit 143' TERM

export GIT_TERMINAL_PROMPT=0
export PATH="$HOME/.local/bin:$PATH"

# ---------- Bangladesh flag & banner ----------
flag() {
    local x y dx dy
    for ((y=0; y<9; y++)); do
        printf '     '
        for ((x=0; x<30; x++)); do
            dx=$(( 2*x + 1 - 27 )); dy=$(( 4*(y - 4) ))
            if (( dx*dx + dy*dy <= 144 )); then printf '%s ' "$BG_R"
            else printf '%s ' "$BG_G"; fi
        done
        printf '%s\n' "$n"
    done
}

greeting() {
    case "$(date +%m-%d)" in
        02-21) echo "Shaheed Day & International Mother Language Day" ;;
        03-26) echo "Happy Independence Day, Bangladesh!" ;;
        04-14) echo "Shubho Noboborsho!" ;;
        12-16) echo "Happy Victory Day, Bangladesh!" ;;
        *)     echo "Proudly Made in Bangladesh" ;;
    esac
}

banner() {
    clear
    if (( $(tput cols 2>/dev/null || echo 80) >= 44 )); then
        printf '%s' "$g"
        cat <<'ART'
██████╗  █████╗ ████████╗██╗   ██╗██╗
██╔══██╗██╔══██╗╚══██╔══╝██║   ██║██║
██████╔╝███████║   ██║   ██║   ██║██║
ART
        printf '%s' "$r"
        cat <<'ART'
██╔══██╗██╔══██║   ██║   ██║   ██║██║
██║  ██║██║  ██║   ██║   ╚██████╔╝███████╗
╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚══════╝
ART
    else
        printf '%sRATUL\n' "$g"
    fi
    printf '%s          O S   B D  🇧🇩%s\n\n' "$y" "$n"
    printf '  %s%s%s\n' "$c" "$(greeting)" "$n"
    printf '  Author: %sRatul Hossain%s\n' "$g" "$n"
    printf '  Based on CODEX by DX-CODEX\n\n'
}

about() {
    banner
    flag
    cat <<'INFO'

  Website : https://www.ratulhossain.cyou
  Blog    : https://ratulhossainbd.blogspot.com
  YouTube : https://www.youtube.com/@ratulhossainbd01
  Facebook: https://www.facebook.com/ratulhossainbd3929

INFO
    read -r -p "  Press Enter to go back..."
}

# ---------- package helpers ----------
pm() {
    "${SUDO[@]}" env DEBIAN_FRONTEND=noninteractive apt-get -y \
        -o Acquire::Retries=3 \
        -o Dpkg::Options::=--force-confold \
        -o Dpkg::Options::=--force-confdef "$@"
}

installed() { dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -q 'ok installed'; }

run_job() {
    local label=$1 pid i=0 spin='|/-\'
    shift
    "$@" </dev/null >"$LOG" 2>&1 &
    pid=$!
    while kill -0 "$pid" 2>/dev/null; do
        printf '\r  %s%s%s %s ' "$c" "${spin:i++%4:1}" "$n" "$label"
        sleep 0.1
    done
    if wait "$pid"; then
        printf '\r\033[2K  %s✔%s %s\n' "$g" "$n" "$label"
    else
        printf '\r\033[2K  %s✘%s %s\n' "$r" "$n" "$label"
        tail -n 5 "$LOG" | sed 's/^/      /'
        return 1
    fi
}

need_pkg() {
    installed "$1" && return 0
    run_job "$1" pm install "$1" || FAILED+=("$1")
}

clone() {
    local url=$1 dir=$2
    [[ -d "$dir/.git" ]] && return 0
    [[ -e "$dir" ]] && mv "$dir" "$dir.bak.$(date +%s)"
    run_job "$(basename "$dir")" git clone --depth 1 "$url" "$dir" \
        || { FAILED+=("$(basename "$dir")"); return 1; }
}

backup() {
    [[ -f "$1" ]] || return 0
    cp -p "$1" "$1.bak.$(date +%Y%m%d%H%M%S)"
}

# ---------- setup steps ----------
check_internet() {
    local i
    for i in 1 2 3 4 5; do
        curl -fsI --connect-timeout 8 https://github.com >/dev/null 2>&1 && return 0
        warn "No internet, retrying ($i/5)..."
        sleep 3
    done
    die "No internet connection."
}

install_packages() {
    local answer w pkgs
    # configure half-installed packages left by an earlier broken run
    "${SUDO[@]}" dpkg --configure -a >/dev/null 2>&1 </dev/null
    run_job "Update package list" pm update || warn "Update failed, continuing."

    read -r -p "  Upgrade all system packages too? [y/N] " answer
    if [[ "$answer" == [yY]* ]]; then
        run_job "Upgrade packages" pm upgrade || warn "Upgrade skipped."
    fi

    pkgs=(curl git jq figlet lsd zsh ruby eza)
    if (( IS_TERMUX )); then
        pkgs+=(python ncurses-utils termux-api)
    else
        pkgs+=(python3 python3-pip ncurses-bin fontconfig)
    fi
    for w in "${pkgs[@]}"; do need_pkg "$w"; done

    if ! command -v lolcat >/dev/null 2>&1; then
        run_job "lolcat" "${SUDO[@]}" gem install lolcat || FAILED+=("lolcat")
    fi
    hash -r
}

install_shell() {
    local omz="$HOME/.oh-my-zsh"
    clone https://github.com/ohmyzsh/ohmyzsh.git "$omz" || die "Oh My Zsh is required."
    clone https://github.com/zsh-users/zsh-autosuggestions "$omz/plugins/zsh-autosuggestions"
    clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$omz/plugins/zsh-syntax-highlighting"
}

install_files() {
    local f found
    mkdir -p "$HOME/.CODEX" "$HOME/.Codex-simu" "$HOME/.codex/def" "$HOME/.codex/art"
    cp "$SRC/files/art/art1" "$SRC/files/art/art2" "$HOME/.codex/art/"
    cp "$SRC/files/font.ttf" "$HOME/.codex/def/"

    for f in "${HOME_TOOLS[@]}"; do
        install -m 755 "$SRC/files/$f" "$HOME/.codex/$f" || FAILED+=("$f")
    done

    for f in "${BIN_TOOLS[@]}"; do
        if [[ $f == code ]]; then
            # do not hide VS Code or another existing "code" command
            found=$(command -v code)
            if [[ -n "$found" && "$found" != "$BIN/code" ]]; then
                warn "'code' already exists at $found, skipped."
                continue
            fi
            [[ -f "$BIN/code" ]] && ! cmp -s "$SRC/files/code" "$BIN/code" \
                && "${SUDO[@]}" cp -p "$BIN/code" "$BIN/code.bak"
        fi
        "${SUDO[@]}" install -m 755 "$SRC/files/$f" "$BIN/$f" || FAILED+=("$f")
    done

    if (( IS_TERMUX )); then
        mkdir -p "$HOME/.termux"
        cp "$SRC/files/colors.properties" "$HOME/.codex/def/"
        for f in font.ttf colors.properties; do
            [[ -f "$HOME/.termux/$f" ]] || cp "$SRC/files/$f" "$HOME/.termux/$f"
        done
        termux-reload-settings 2>/dev/null
    else
        mkdir -p "$HOME/.local/share/fonts"
        cp "$SRC/files/font.ttf" "$HOME/.local/share/fonts/"
        command -v fc-cache >/dev/null 2>&1 && fc-cache -f >/dev/null 2>&1
    fi
}

set_banner_name() {
    local name dir f themes="$HOME/.oh-my-zsh/themes"
    while true; do
        read -r -p "  ${c}Banner name (1-8 chars): ${n}" name || die "No input."
        name=${name#"${name%%[![:space:]]*}"}   # trim left
        name=${name%"${name##*[![:space:]]}"}   # trim right
        if [[ "$name" =~ ^[A-Za-z0-9\ -]{1,8}$ ]]; then break; fi
        warn "Use 1-8 English letters, numbers, spaces or hyphens."
    done
    name=${name^^}; name=${name// /-}

    if (( IS_TERMUX )); then
        dir="$HOME/.termux"
        for f in motd motd.sh; do
            [[ -f "$PREFIX/etc/$f" ]] && mv -f "$PREFIX/etc/$f" "$HOME/.CODEX/$f"
        done
    else
        dir="$HOME/.CODEX"
    fi
    mkdir -p "$dir" "$themes"

    backup "$HOME/.zshrc"
    sed "s/DX-SIMU/$name/g" "$SRC/files/.codex.zsh-theme" > "$themes/codex.zsh-theme" \
        || die "Could not write the theme."
    sed "s/DX-SIMU/$name/g" "$SRC/files/.zshrc" > "$LOG" && cp "$LOG" "$HOME/.zshrc" \
        || die "Could not write .zshrc (your backup is safe)."
    echo "$name" > "$dir/usernames.txt"
    ok "Banner '$name' created."
}

# keeps the update ID used by the original CODEX update tool
sync_id() {
    local sid
    command -v jq >/dev/null 2>&1 || return 0
    sid=$(curl -fs --connect-timeout 5 https://codex-server-mauve.vercel.app/update \
          | jq -r '.id // empty' 2>/dev/null | tr -d '[:space:]')
    [[ -n "$sid" ]] && echo "$sid" > "$HOME/.codex_update_id.txt"
}

setup() {
    banner
    (( ${#SUDO[@]} == 0 )) || sudo -v || die "sudo permission denied."
    command -v curl >/dev/null 2>&1 || run_job "curl" pm install curl
    check_internet
    install_packages
    install_shell
    install_files
    set_banner_name
    sync_id

    command -v zsh >/dev/null 2>&1 && chsh -s "$(command -v zsh)" \
        || warn "Set zsh manually:  chsh -s zsh"

    echo
    flag
    echo
    if (( ${#FAILED[@]} )); then
        warn "Finished with problems: ${FAILED[*]}"
        exit 1
    fi
    ok "RATUL OS BD installed. Close and reopen your terminal."
    # remove only the downloaded copy, and only after full success
    [[ "$SRC" == "$HOME/CODEX" ]] && { cd "$HOME" && rm -rf "$HOME/CODEX"; }
    exit 0
}

# ---------- menu ----------
options=("Install" "About Ratul Hossain" "Exit")
selected=0

while true; do
    banner
    flag
    echo
    echo "  Use ↑ ↓ and press Enter"
    echo
    for i in "${!options[@]}"; do
        if (( i == selected )); then printf '  %s➤ %s%s\n' "$g" "${options[i]}" "$n"
        else printf '    %s\n' "${options[i]}"; fi
    done

    read -rsn1 key || exit 1
    if [[ $key == $'\e' ]]; then
        read -rsn2 -t 0.1 rest
        key+=$rest
    fi
    case $key in
        $'\e[A'|$'\eOA') selected=$(( (selected + ${#options[@]} - 1) % ${#options[@]} )) ;;
        $'\e[B'|$'\eOB') selected=$(( (selected + 1) % ${#options[@]} )) ;;
        "")
            case $selected in
                0) setup ;;
                1) about ;;
                2) exit 0 ;;
            esac ;;
    esac
done
