#!/usr/bin/env bash
# okaru-nvim: instalador para Linux y macOS.
#   curl -fsSL https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/MrAndyVF/okaru-nvim/main/install.sh | bash -s -- --yes
set -euo pipefail

readonly REPO_URL="https://github.com/MrAndyVF/okaru-nvim.git"
readonly NVIM_MIN="0.11.2"
STAMP=$(date +%Y%m%d-%H%M%S)
readonly STAMP
# Lo que se copia a la carpeta de Neovim (el resto del repo es del instalador y del CI).
readonly CONFIG_ITEMS=(init.lua lazyvim.json lua colors)

YES=false DEPS=true FONT=true SYNC=true LOGO=false SOURCE=""
readonly ORIG_PATH=$PATH

case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in es*) ES=true ;; *) ES=false ;; esac
t() { if $ES; then printf '%s' "$1"; else printf '%s' "$2"; fi; }
say() { printf '\033[1;36m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*" >&2; }
die() {
  printf '\033[1;31mxx\033[0m %s\n' "$*" >&2
  exit 1
}

usage() {
  cat <<EOF
okaru-nvim — $(t "Neovim (LazyVim) con la identidad de OKARU" "Neovim (LazyVim) with the OKARU look")

$(t "Uso" "Usage"): install.sh [--yes] [--no-deps] [--no-font] [--no-sync] [--source DIR]

  -y, --yes      $(t "no pregunta nada" "don't ask anything")
  --no-deps      $(t "no instala dependencias (solo la config)" "skip dependencies (config only)")
  --no-font      $(t "no instala JetBrainsMono Nerd Font" "skip JetBrainsMono Nerd Font")
  --no-sync      $(t "no descarga los plugins ahora (lo hace nvim al abrirse)" "don't download plugins now (nvim does it on first start)")
  --source DIR   $(t "usa una copia local del repo en vez de clonarlo" "use a local copy of the repo instead of cloning it")
EOF
}

while (($#)); do
  case $1 in
    -y | --yes) YES=true ;;
    --no-deps) DEPS=false ;;
    --no-font) FONT=false ;;
    --no-sync) SYNC=false ;;
    --okaru) LOGO=true ;;
    --source)
      [[ $# -ge 2 ]] || die "--source DIR"
      SOURCE=$2
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *) die "$(t "opción desconocida" "unknown option"): $1" ;;
  esac
  shift
done

# Con curl | bash la entrada estándar es el script: las preguntas leen de la terminal.
confirm() {
  $YES && return 0
  [[ -r /dev/tty ]] || return 0
  local answer
  read -r -p "$1 [S/n] " answer </dev/tty || return 0
  [[ -z $answer || $answer =~ ^[sSyY] ]]
}

need() { command -v "$1" >/dev/null 2>&1; }

SUDO=""
if [[ $(id -u) -ne 0 ]]; then
  need sudo && SUDO=sudo
fi
as_root() {
  if [[ -z $SUDO && $(id -u) -ne 0 ]]; then
    die "$(t "hace falta root o sudo para instalar paquetes; usa --no-deps" "root or sudo is needed to install packages; use --no-deps")"
  fi
  $SUDO "$@"
}

version_ge() { [[ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" == "$2" ]]; }
nvim_version() { nvim --version 2>/dev/null | head -n1 | sed -n 's/^NVIM v\([0-9.]*\).*/\1/p'; }

# --- Descargas de GitHub verificadas con el sha256 que publica la API de releases ---
LOCAL_BIN="$HOME/.local/bin"
LOCAL_OPT="$HOME/.local/opt"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

sha256_of() {
  if need sha256sum; then sha256sum "$1" | cut -d' ' -f1; else shasum -a 256 "$1" | cut -d' ' -f1; fi
}

# gh_asset <owner/repo> <regex del nombre> → "url sha256" de la última release.
gh_asset() {
  need python3 || die "$(t "falta python3 para leer la API de GitHub" "python3 is needed to read the GitHub API")"
  # Sin token, GitHub limita la API a 60 consultas por hora por IP (los runners de CI la comparten).
  local auth=()
  local token=${GITHUB_TOKEN:-${GH_TOKEN:-}}
  [[ -n $token ]] && auth=(-H "Authorization: Bearer $token")
  curl -fsSL --retry 3 --proto '=https' --tlsv1.2 -H 'Accept: application/vnd.github+json' ${auth[@]+"${auth[@]}"} \
    "https://api.github.com/repos/$1/releases/latest" | python3 -I -c '
import json, re, sys
pattern = re.compile(sys.argv[1], re.I)
for a in json.load(sys.stdin)["assets"]:
    if pattern.search(a["name"]):
        digest = a.get("digest") or ""
        if not digest.startswith("sha256:"):
            sys.exit("sin sha256 publicado / no published sha256: " + a["name"])
        print(a["browser_download_url"], digest[7:])
        break
else:
    sys.exit("no asset: " + sys.argv[1])
' "$2"
}

# fetch <owner/repo> <regex> <destino>: descarga y comprueba el hash; si no coincide, aborta.
fetch() {
  local url sum
  read -r url sum < <(gh_asset "$1" "$2") || die "$1: $(t "no se encontró la descarga" "download not found")"
  say "$(t "Descargando" "Downloading") ${url##*/}"
  curl -fsSL --retry 3 --proto '=https' --tlsv1.2 -o "$3" "$url"
  [[ $(sha256_of "$3") == "$sum" ]] || die "${url##*/}: $(t "el sha256 no coincide" "sha256 mismatch")"
}

linux_arch() {
  case $(uname -m) in
    x86_64 | amd64) echo x86_64 ;;
    aarch64 | arm64) echo arm64 ;;
    *) die "$(t "arquitectura no soportada" "unsupported architecture"): $(uname -m)" ;;
  esac
}

install_nvim_release() {
  local arch
  arch=$(linux_arch)
  fetch neovim/neovim "^nvim-linux-$arch\\.tar\\.gz$" "$TMP/nvim.tar.gz"
  rm -rf "$LOCAL_OPT/nvim"
  mkdir -p "$LOCAL_OPT/nvim" "$LOCAL_BIN"
  tar -xzf "$TMP/nvim.tar.gz" -C "$LOCAL_OPT/nvim" --strip-components=1
  ln -sf "$LOCAL_OPT/nvim/bin/nvim" "$LOCAL_BIN/nvim"
}

install_lazygit_release() {
  local arch
  arch=$(linux_arch)
  fetch jesseduffield/lazygit "^lazygit_.*_linux_$arch\\.tar\\.gz$" "$TMP/lazygit.tar.gz"
  mkdir -p "$LOCAL_BIN"
  tar -xzf "$TMP/lazygit.tar.gz" -C "$TMP" lazygit
  install -m 755 "$TMP/lazygit" "$LOCAL_BIN/lazygit"
}

install_tree_sitter_release() {
  local arch
  arch=$(linux_arch)
  [[ $arch == x86_64 ]] && arch=x64
  fetch tree-sitter/tree-sitter "^tree-sitter-cli-linux-$arch\\.zip$" "$TMP/ts.zip"
  mkdir -p "$LOCAL_BIN"
  (cd "$TMP" && unzip -o -q ts.zip)
  install -m 755 "$TMP/tree-sitter" "$LOCAL_BIN/tree-sitter"
}

install_font_release() {
  local dir="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/JetBrainsMonoNerdFont"
  [[ -d $dir ]] && return 0
  fetch ryanoasis/nerd-fonts '^JetBrainsMono\.tar\.xz$' "$TMP/font.tar.xz"
  mkdir -p "$dir"
  tar -xJf "$TMP/font.tar.xz" -C "$dir"
  need fc-cache && fc-cache -f "$dir" >/dev/null 2>&1 || true
}

# --- Dependencias por sistema ---
deps_macos() {
  need brew || die "$(t "instala Homebrew primero: https://brew.sh" "install Homebrew first: https://brew.sh")"
  xcode-select -p >/dev/null 2>&1 || warn "$(t "faltan las Command Line Tools (compilador para Tree-sitter): xcode-select --install" "Command Line Tools are missing (compiler for Tree-sitter): xcode-select --install")"
  brew install neovim git ripgrep fd lazygit tree-sitter-cli node
  $FONT && brew install --cask font-jetbrains-mono-nerd-font
  return 0
}

deps_linux() {
  local id like
  # shellcheck source=/dev/null
  id=$(. /etc/os-release 2>/dev/null && echo "${ID:-}")
  # shellcheck source=/dev/null
  like=$(. /etc/os-release 2>/dev/null && echo "${ID_LIKE:-}")
  case " $id $like " in
    *" arch "*)
      as_root pacman -S --needed --noconfirm neovim git ripgrep fd lazygit tree-sitter-cli gcc make nodejs npm unzip curl
      $FONT && as_root pacman -S --needed --noconfirm ttf-jetbrains-mono-nerd
      ;;
    *" fedora "*)
      as_root dnf install -y neovim git ripgrep fd-find tree-sitter-cli gcc make nodejs npm unzip curl python3
      need lazygit || install_lazygit_release
      $FONT && install_font_release
      ;;
    *" debian "* | *" ubuntu "*)
      as_root apt-get update
      as_root apt-get install -y git ripgrep fd-find gcc make nodejs npm unzip curl python3 xz-utils fontconfig
      as_root apt-get install -y neovim || true
      # Debian/Ubuntu llaman fdfind al binario de fd.
      if ! need fd && need fdfind; then
        mkdir -p "$LOCAL_BIN"
        ln -sf "$(command -v fdfind)" "$LOCAL_BIN/fd"
      fi
      need lazygit || install_lazygit_release
      need tree-sitter || install_tree_sitter_release
      $FONT && install_font_release
      ;;
    *)
      warn "$(t "distribución no reconocida: instala tú ripgrep, fd, gcc, make, nodejs, npm y unzip" "unknown distribution: install ripgrep, fd, gcc, make, nodejs, npm and unzip yourself")"
      need lazygit || install_lazygit_release
      need tree-sitter || install_tree_sitter_release
      $FONT && install_font_release
      ;;
  esac
  # Los repos de algunas distros traen un Neovim más viejo de lo que pide LazyVim.
  export PATH="$LOCAL_BIN:$PATH"
  local v
  v=$(nvim_version)
  if [[ -z $v ]] || ! version_ge "$v" "$NVIM_MIN"; then
    say "$(t "Neovim ${v:-ausente} es anterior a $NVIM_MIN: se instala la versión oficial en ~/.local" "Neovim ${v:-missing} is older than $NVIM_MIN: installing the official build in ~/.local")"
    install_nvim_release
  fi
}

install_deps() {
  case $(uname -s) in
    Darwin) deps_macos ;;
    Linux) deps_linux ;;
    *) die "$(t "sistema no soportado; en Windows usa install.ps1" "unsupported system; on Windows use install.ps1")" ;;
  esac
}

# --- Configuración ---
# Config, plugins y datos, estado y caché: todo se aparta para que la instalación quede limpia.
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
NVIM_DIRS=("$CONFIG" "${XDG_DATA_HOME:-$HOME/.local/share}/nvim" "${XDG_STATE_HOME:-$HOME/.local/state}/nvim" "${XDG_CACHE_HOME:-$HOME/.cache}/nvim")

backup_existing() {
  local dir found=()
  for dir in "${NVIM_DIRS[@]}"; do [[ -e $dir ]] && found+=("$dir"); done
  ((${#found[@]})) || return 0
  say "$(t "Ya hay una configuración de Neovim; se aparta con el sufijo .bak-$STAMP:" "An existing Neovim setup will be moved aside with the .bak-$STAMP suffix:")"
  printf '   %s\n' "${found[@]}"
  confirm "$(t "¿Continuar?" "Continue?")" || die "$(t "cancelado" "cancelled")"
  for dir in "${found[@]}"; do mv "$dir" "$dir.bak-$STAMP"; done
}

install_config() {
  local src=$SOURCE item
  if [[ -z $src ]]; then
    need git || die "$(t "falta git" "git is missing")"
    git clone --depth 1 --quiet "$REPO_URL" "$TMP/repo"
    src="$TMP/repo"
  fi
  for item in "${CONFIG_ITEMS[@]}"; do
    [[ -e $src/$item ]] || die "$src: $(t "no es una copia de okaru-nvim" "not an okaru-nvim checkout") ($item)"
  done
  mkdir -p "$CONFIG"
  for item in "${CONFIG_ITEMS[@]}"; do cp -R "$src/$item" "$CONFIG/"; done
  if $LOGO; then
    : >"$CONFIG/.okaru"
    say "郁"
  fi
}

main() {
  say "okaru-nvim"
  if $DEPS; then
    install_deps
  else
    export PATH="$LOCAL_BIN:$PATH"
  fi
  need nvim || die "$(t "no se encontró nvim" "nvim not found")"
  backup_existing
  install_config
  if $SYNC; then
    say "$(t "Descargando plugins (puede tardar un par de minutos)" "Downloading plugins (this can take a couple of minutes)")"
    nvim --headless "+Lazy! sync" +qa >/dev/null 2>&1 || warn "$(t "Lazy no terminó; se completa al abrir nvim" "Lazy did not finish; it completes when nvim starts")"
  fi
  say "$(t "Listo. Abre nvim; los servidores de lenguaje se instalan al abrir el primer archivo." "Done. Open nvim; language servers install when you open the first file.")"
  $FONT && say "$(t "Usa «JetBrainsMono Nerd Font» en tu terminal para ver los iconos." "Set «JetBrainsMono Nerd Font» in your terminal to see the icons.")"
  [[ :$ORIG_PATH: == *":$LOCAL_BIN:"* || ! -d $LOCAL_BIN ]] ||
    warn "$(t "agrega ~/.local/bin a tu PATH" "add ~/.local/bin to your PATH")"
}

main
