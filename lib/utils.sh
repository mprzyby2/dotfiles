#!/usr/bin/env bash
# lib/utils.sh — wspólne funkcje dla wszystkich install.sh
# Użycie: source "$(dirname "$0")/../lib/utils.sh"

# ─── Kolory ───────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
RESET='\033[0m'

# ─── Logging ──────────────────────────────────────────────────────────────────
log_info() { echo -e "${BLUE}[INFO]${RESET}  $*"; }
log_ok() { echo -e "${GREEN}[OK]${RESET}    $*"; }
log_warn() { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
log_error() { echo -e "${RED}[ERROR]${RESET} $*" >&2; }
log_section() { echo -e "\n${BOLD}━━━ $* ━━━${RESET}"; }

# ─── Wykrywanie systemu ───────────────────────────────────────────────────────
detect_os() {
  # Zwraca: arch | ubuntu | debian | fedora | unknown
  if [[ -f /etc/arch-release ]]; then
    echo "arch"
  elif grep -qi microsoft /proc/version 2>/dev/null; then
    # WSL2 — sprawdź jaka dystrybucja pod spodem
    if [[ -f /etc/debian_version ]]; then
      echo "ubuntu" # WSL2 Ubuntu traktujemy jak ubuntu
    else
      echo "wsl"
    fi
  elif [[ -f /etc/debian_version ]]; then
    if grep -qi ubuntu /etc/os-release 2>/dev/null; then
      echo "ubuntu"
    else
      echo "debian"
    fi
  elif [[ -f /etc/fedora-release ]]; then
    echo "fedora"
  else
    echo "unknown"
  fi
}

# Wykryj raz i wyeksportuj
OS="$(detect_os)"
export OS

is_wsl() {
  grep -qi microsoft /proc/version 2>/dev/null
}

is_arch() { [[ "$OS" == "arch" ]]; }
is_ubuntu() { [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; }
is_fedora() { [[ "$OS" == "fedora" ]]; }

# ─── Menedżer pakietów ────────────────────────────────────────────────────────
# Użycie: install_pkg <arch_pkg> [ubuntu_pkg] [fedora_pkg]
# Jeśli ubuntu_pkg pominięty — użyje arch_pkg jako nazwy (często ta sama)
install_pkg() {
  local arch_pkg="${1:?install_pkg wymaga nazwy pakietu}"
  local ubuntu_pkg="${2:-$arch_pkg}"
  local fedora_pkg="${3:-$arch_pkg}"

  if is_arch; then
    _install_arch "$arch_pkg"
  elif is_ubuntu; then
    _install_apt "$ubuntu_pkg"
  elif is_fedora; then
    _install_dnf "$fedora_pkg"
  else
    log_error "Nieznana dystrybucja: $OS — nie można zainstalować $arch_pkg"
    return 1
  fi
}

_install_arch() {
  local pkg="$1"
  # Najpierw sprawdź pacman, potem yay (AUR)
  if pacman -Qi "$pkg" &>/dev/null; then
    log_info "Już zainstalowany (pacman): $pkg"
    return 0
  fi
  if command -v yay &>/dev/null; then
    if yay -Qi "$pkg" &>/dev/null; then
      log_info "Już zainstalowany (AUR): $pkg"
      return 0
    fi
    log_info "Instaluję (yay): $pkg"
    yay -S --noconfirm --needed "$pkg"
  else
    log_info "Instaluję (pacman): $pkg"
    sudo pacman -S --noconfirm --needed "$pkg"
  fi
}

_install_apt() {
  local pkg="$1"
  if dpkg -l "$pkg" 2>/dev/null | grep -q '^ii'; then
    log_info "Już zainstalowany (apt): $pkg"
    return 0
  fi
  log_info "Instaluję (apt): $pkg"
  sudo apt-get install -y "$pkg"
}

_install_dnf() {
  local pkg="$1"
  if rpm -q "$pkg" &>/dev/null; then
    log_info "Już zainstalowany (dnf): $pkg"
    return 0
  fi
  log_info "Instaluję (dnf): $pkg"
  sudo dnf install -y "$pkg"
}

# Instalacja listy pakietów naraz (szybciej niż jeden po jednym)
install_pkgs_arch() { sudo pacman -S --noconfirm --needed "$@"; }
install_pkgs_apt() { sudo apt-get install -y "$@"; }
install_pkgs_dnf() { sudo dnf install -y "$@"; }

# ─── Stow ─────────────────────────────────────────────────────────────────────
# Użycie: stow_package <nazwa_pakietu>
# Zakłada że wywołujemy z katalogu ~/dotfiles
stow_package() {
  local pkg="${1:?stow_package wymaga nazwy pakietu}"
  local dotfiles_dir
  dotfiles_dir="$(cd "$(dirname "$0")/.." && pwd)"

  if ! command -v stow &>/dev/null; then
    log_error "GNU Stow nie jest zainstalowany — uruchom najpierw: install_pkg stow"
    return 1
  fi

  log_info "Stow: $pkg → $HOME"
  # --restow: usuń stare symlinki i utwórz nowe (idempotentne)
  stow --dir="$dotfiles_dir" --target="$HOME" --restow "$pkg"
  log_ok "Stow: $pkg gotowy"
}

# ─── Pomocnicze ───────────────────────────────────────────────────────────────
# Sprawdź czy komenda istnieje
has_cmd() { command -v "$1" &>/dev/null; }

# Utwórz katalog jeśli nie istnieje
ensure_dir() {
  local dir="$1"
  if [[ ! -d "$dir" ]]; then
    mkdir -p "$dir"
    log_info "Utworzono katalog: $dir"
  fi
}

# Aktualizuj indeks pakietów (raz na sesję bootstrapa)
_APT_UPDATED=0
apt_update_once() {
  if [[ "$_APT_UPDATED" -eq 0 ]] && is_ubuntu; then
    log_info "apt-get update..."
    sudo apt-get update -qq
    _APT_UPDATED=1
  fi
}
