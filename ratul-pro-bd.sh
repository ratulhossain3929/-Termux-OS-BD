#!/usr/bin/env bash
# RATUL OS BD — By Ratul Hossain
# Made in Bangladesh 🇧🇩 | Dream Big. Build Bigger. Rise Bangladesh.
# Supports Termux, Debian, Ubuntu and Kali Linux.

set -Eeuo pipefail
IFS=$'\n\t'

APP_NAME="RATUL OS BD"
APP_VERSION="2.0.0"
AUTHOR="Ratul Hossain"
HOME_URL="https://www.ratulhossain.cyou"
BLOG_URL="https://ratulhossainbd.blogspot.com"
YOUTUBE_URL="https://www.youtube.com/@ratulhossainbd01"
FACEBOOK_URL="https://www.facebook.com/ratulhossainbd3929"

CONFIG_DIR="${HOME}/.ratul-os"
CONFIG_FILE="${CONFIG_DIR}/ratul.zsh"
LOG_FILE="${CONFIG_DIR}/install.log"
BACKUP_DIR="${CONFIG_DIR}/backups"

# Colors
if [[ -t 1 ]]; then
  R=$'\033[1;31m'; G=$'\033[1;32m'; Y=$'\033[1;33m'
  B=$'\033[1;34m'; C=$'\033[1;36m'; M=$'\033[1;35m'
  W=$'\033[1;37m'; DIM=$'\033[2m'; RESET=$'\033[0m'
else
  R=''; G=''; Y=''; B=''; C=''; M=''; W=''; DIM=''; RESET=''
fi

IS_TERMUX=0
if [[ -d "/data/data/com.termux/files/usr" || "${PREFIX:-}" == *com.termux* ]]; then
  IS_TERMUX=1
fi

SUDO=()
if (( IS_TERMUX == 0 )) && [[ "${EUID}" -ne 0 ]]; then
  if command -v sudo >/dev/null 2>&1; then
    SUDO=(sudo)
  else
    printf '%s\n' "${R}[!] sudo not found. Run as root or install sudo first.${RESET}" >&2
    exit 1
  fi
fi

mkdir -p "$CONFIG_DIR" "$BACKUP_DIR"
: > /dev/null
touch "$LOG_FILE"

cleanup() {
  printf '\033[?25h' 2>/dev/null || true
}
trap cleanup EXIT
trap 'printf "\n%b[!] Interrupted. No personal files were intentionally removed.%b\n" "$Y" "$RESET"; exit 130' INT TERM

log() { printf '[%s] %s\n' "$(date '+%F %T' 2>/dev/null || echo now)" "$*" >> "$LOG_FILE"; }
info() { printf '%b[+]%b %s\n' "$G" "$RESET" "$*"; }
warn() { printf '%b[!]%b %s\n' "$Y" "$RESET" "$*"; }
error() { printf '%b[x]%b %s\n' "$R" "$RESET" "$*" >&2; }
pause() { printf '\n%bPress Enter to continue...%b' "$DIM" "$RESET"; read -r _ || true; }

header() {
  clear 2>/dev/null || true
  printf '%b' "$C"
  cat <<'ART'
╔══════════════════════════════════════════════════════════╗
║                                                          ║
║   ██████╗  █████╗ ████████╗██╗   ██╗██╗      ██████╗     ║
║   ██╔══██╗██╔══██╗╚══██╔══╝██║   ██║██║     ██╔═══██╗    ║
║   ██████╔╝███████║   ██║   ██║   ██║██║     ██║   ██║    ║
║   ██╔══██╗██╔══██║   ██║   ██║   ██║██║     ██║   ██║    ║
║   ██║  ██║██║  ██║   ██║   ╚██████╔╝███████╗╚██████╔╝    ║
║   ╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚══════╝ ╚═════╝     ║
║                                                          ║
║                    O S   B D                             ║
╚══════════════════════════════════════════════════════════╝
ART
  printf '%b' "$RESET"
  printf '%b  %s v%s  •  By %s%b\n' "$W" "$APP_NAME" "$APP_VERSION" "$AUTHOR" "$RESET"
  printf '%b  Made in Bangladesh 🇧🇩  |  Dream Big. Build Bigger. Rise Bangladesh.%b\n\n' "$G" "$RESET"
}

detect_platform() {
  if (( IS_TERMUX )); then
    PLATFORM="Termux"
    PKG_MANAGER="pkg"
  elif command -v apt-get >/dev/null 2>&1; then
    PLATFORM="$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-Linux}")"
    PKG_MANAGER="apt"
  else
    PLATFORM="Unsupported Linux"
    PKG_MANAGER="unknown"
  fi
}

open_url() {
  local url="$1"
  if command -v termux-open-url >/dev/null 2>&1; then
    termux-open-url "$url" >/dev/null 2>&1 || warn "Could not open link automatically: $url"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$url" >/dev/null 2>&1 || warn "Could not open link automatically: $url"
  else
    printf '%b%s%b\n' "$C" "$url" "$RESET"
  fi
}

show_profile() {
  header
  printf '%bDeveloper Profile%b\n\n' "$Y" "$RESET"
  printf '  Author   : %s\n' "$AUTHOR"
  printf '  Project  : %s\n' "$APP_NAME"
  printf '  Country  : Bangladesh 🇧🇩\n'
  printf '  Website  : %s\n' "$HOME_URL"
  printf '  Blog     : %s\n' "$BLOG_URL"
  printf '  YouTube  : %s\n' "$YOUTUBE_URL"
  printf '  Facebook : %s\n' "$FACEBOOK_URL"
  printf '\n%b“Rise Bangladesh — one dream, one build at a time.”%b\n' "$G" "$RESET"
  pause
}

show_system_info() {
  header
  printf '%bSystem Information%b\n\n' "$Y" "$RESET"
  printf '  Platform : %s\n' "$PLATFORM"
  printf '  Kernel   : %s\n' "$(uname -sr 2>/dev/null || echo unknown)"
  printf '  Device   : %s\n' "$(uname -n 2>/dev/null || echo unknown)"
  printf '  Shell    : %s\n' "${SHELL:-unknown}"
  printf '  Bash     : %s\n' "${BASH_VERSION:-unknown}"
  printf '  Storage  :\n'
  df -h "$HOME" 2>/dev/null | awk 'NR==1 || NR==2 {print "    " $0}'
  printf '\n'
  pause
}

package_update() {
  if (( IS_TERMUX )); then
    pkg update -y
  else
    "${SUDO[@]}" apt-get update
  fi
}

install_packages() {
  header
  if [[ "$PKG_MANAGER" == "unknown" ]]; then
    error "This installer supports Termux and apt-based Linux (Debian/Ubuntu/Kali)."
    pause
    return 1
  fi

  info "Detected: $PLATFORM"
  info "Updating package lists..."
  if ! package_update 2>&1 | tee -a "$LOG_FILE"; then
    error "Package update failed. Check your internet connection and repository."
    pause
    return 1
  fi

  local packages
  if (( IS_TERMUX )); then
    packages=(git curl wget python nano zsh openssh ncurses-utils)
  else
    packages=(git curl wget python3 nano zsh openssh-client ncurses-bin)
  fi

  info "Installing essential developer packages..."
  if (( IS_TERMUX )); then
    pkg install -y "${packages[@]}" 2>&1 | tee -a "$LOG_FILE"
  else
    "${SUDO[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y "${packages[@]}" 2>&1 | tee -a "$LOG_FILE"
  fi

  info "Core packages installed."
  install_zsh_theme
  printf '\n%bSetup finished. Open a new Zsh session with: zsh%b\n' "$G" "$RESET"
  pause
}

install_zsh_theme() {
  local zshrc="$HOME/.zshrc"
  local stamp
  stamp="$(date +%Y%m%d-%H%M%S 2>/dev/null || echo backup)"
  mkdir -p "$BACKUP_DIR"

  if [[ -f "$zshrc" ]] && ! grep -q 'RATUL-OS-BD-START' "$zshrc"; then
    cp -p "$zshrc" "$BACKUP_DIR/zshrc.$stamp.bak"
    info "Existing .zshrc backed up to $BACKUP_DIR"
  fi

  cat > "$CONFIG_FILE" <<'ZSH'
# RATUL OS BD — custom prompt
autoload -Uz colors && colors
setopt PROMPT_SUBST
PROMPT='%F{green}╭─[%F{cyan}%n@%m%F{green}]─[%F{yellow}%~%F{green}]%f
%F{green}╰─❯ %F{cyan}'
ZSH

  if [[ ! -f "$zshrc" ]]; then
    : > "$zshrc"
  fi

  if ! grep -q 'RATUL-OS-BD-START' "$zshrc"; then
    cat >> "$zshrc" <<'ZSH'

# RATUL-OS-BD-START
[[ -f "$HOME/.ratul-os/ratul.zsh" ]] && source "$HOME/.ratul-os/ratul.zsh"
# RATUL-OS-BD-END
ZSH
  fi
  info "Ratul OS Zsh prompt configured. Existing custom settings were preserved."
}

uninstall_config() {
  header
  warn "This removes only the Ratul OS prompt snippet and its own config."
  warn "It does NOT remove packages, personal files, or your existing shell settings."
  printf 'Continue? [y/N]: '
  read -r answer
  [[ "$answer" =~ ^[Yy]$ ]] || { info "Cancelled."; pause; return; }

  if [[ -f "$HOME/.zshrc" ]]; then
    local tmpfile
    tmpfile="$(mktemp)"
    awk '
      $0 == "# RATUL-OS-BD-START" {skip=1; next}
      $0 == "# RATUL-OS-BD-END" {skip=0; next}
      !skip {print}
    ' "$HOME/.zshrc" > "$tmpfile"
    cat "$tmpfile" > "$HOME/.zshrc"
    rm -f "$tmpfile"
  fi
  rm -f "$CONFIG_FILE"
  info "Ratul OS shell customization removed."
  pause
}

show_links() {
  header
  printf '%bConnect with Ratul Hossain%b\n\n' "$Y" "$RESET"
  printf '  1) Website\n  2) Blog\n  3) YouTube\n  4) Facebook\n  0) Back\n\n'
  printf 'Choose: '
  read -r choice
  case "$choice" in
    1) open_url "$HOME_URL" ;;
    2) open_url "$BLOG_URL" ;;
    3) open_url "$YOUTUBE_URL" ;;
    4) open_url "$FACEBOOK_URL" ;;
    0) return ;;
    *) warn "Invalid option." ;;
  esac
  pause
}

main_menu() {
  local choice
  while true; do
    detect_platform
    header
    printf '%b  SYSTEM%b  %s\n\n' "$M" "$RESET" "$PLATFORM"
    printf '  %b1)%b Install / Update developer environment\n' "$G" "$RESET"
    printf '  %b2)%b System information\n' "$G" "$RESET"
    printf '  %b3)%b Developer profile & social links\n' "$G" "$RESET"
    printf '  %b4)%b Uninstall Ratul OS shell customization\n' "$G" "$RESET"
    printf '  %b0)%b Exit\n\n' "$R" "$RESET"
    printf '%bSelect an option [0-4]: %b' "$C" "$RESET"
    read -r choice || choice=0
    case "$choice" in
      1) install_packages ;;
      2) show_system_info ;;
      3) show_profile; show_links ;;
      4) uninstall_config ;;
      0) printf '\n%bThanks for supporting a Bangladeshi project! 🇧🇩%b\n' "$G" "$RESET"; exit 0 ;;
      *) warn "Invalid option."; sleep 1 ;;
    esac
  done
}

detect_platform
main_menu
