#!/usr/bin/env bash
# Instalador de los dotfiles para Arch Linux y Ubuntu/Debian.
#
#   ./install.sh                 instala todo (pregunta antes de empezar)
#   ./install.sh --dry-run       muestra lo que haría sin cambiar nada
#   ./install.sh --yes           sin preguntas
#   ./install.sh --with-dotnet-java   agrega dotnet y java (C# y Java en nvim)
#   ./install.sh --skip-packages      solo oh-my-zsh, stow, tpm y ajustes (sin instalar paquetes)
#
# Arch tiene todo en los repos oficiales. Ubuntu NO trae Hyprland, Quickshell, awww, etc. en la
# mayoría de versiones: el script instala lo que exista y al final lista lo que falta.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(hypr waybar kitty nvim zsh tmux quickshell theme)
STAMP="$(date +%Y%m%d-%H%M%S)"

DRY_RUN=0
ASSUME_YES=0
WITH_DOTNET_JAVA=0
SKIP_PACKAGES=0
MISSING=()      # paquetes que no existen en los repos de la distro
WARNINGS=()     # pasos que fallaron sin ser críticos

# ---------- utilidades ----------
c_reset=$'\e[0m'; c_bold=$'\e[1m'; c_blue=$'\e[34m'; c_yellow=$'\e[33m'; c_red=$'\e[31m'; c_green=$'\e[32m'
step() { printf '\n%s==>%s %s%s%s\n' "$c_blue" "$c_reset" "$c_bold" "$*" "$c_reset"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '%s  ! %s%s\n' "$c_yellow" "$*" "$c_reset" >&2; WARNINGS+=("$*"); }
die()  { printf '%s  x %s%s\n' "$c_red" "$*" "$c_reset" >&2; exit 1; }

run() {
	if ((DRY_RUN)); then printf '    [dry-run] %s\n' "$*"; return 0; fi
	"$@"
}

# ejecuta un paso opcional: si falla, avisa y sigue
try() {
	if ! run "$@"; then warn "falló: $*"; fi
}

have() { command -v "$1" >/dev/null 2>&1; }

as_root() {
	if [[ $EUID -eq 0 ]]; then run "$@"; else run sudo "$@"; fi
}

confirm() {
	((ASSUME_YES)) && return 0
	local reply
	read -r -p "$1 [s/N] " reply
	[[ "$reply" =~ ^[sSyY]$ ]]
}

usage() {
	sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
	exit 0
}

for arg in "$@"; do
	case "$arg" in
		-n|--dry-run) DRY_RUN=1 ;;
		-y|--yes) ASSUME_YES=1 ;;
		--with-dotnet-java) WITH_DOTNET_JAVA=1 ;;
		--skip-packages) SKIP_PACKAGES=1 ;;
		-h|--help) usage ;;
		*) die "opción desconocida: $arg (usa --help)" ;;
	esac
done

[[ $EUID -ne 0 ]] || die "no lo ejecutes como root: instalaría las configs en /root. Usa tu usuario (pide sudo cuando haga falta)."

# ---------- distribución ----------
detect_distro() {
	[[ -r /etc/os-release ]] || die "no encuentro /etc/os-release"
	# shellcheck disable=SC1091
	. /etc/os-release
	local ids=" ${ID:-} ${ID_LIKE:-} "
	if [[ "$ids" == *" arch "* ]]; then DISTRO=arch
	elif [[ "$ids" == *" ubuntu "* || "$ids" == *" debian "* ]]; then DISTRO=debian
	else die "distribución no soportada (${PRETTY_NAME:-desconocida}); solo Arch y Ubuntu/Debian"; fi
	DISTRO_NAME="${PRETTY_NAME:-$DISTRO}"
}

# ---------- listas de paquetes ----------
# Arch: todos en core/extra.
ARCH_DESKTOP=(
	hyprland hyprlock hyprsunset hyprpicker xdg-desktop-portal-hyprland polkit-kde-agent
	quickshell qt6-svg qt6-wayland adwaita-icon-theme
	waybar kitty chromium awww cliphist wl-clipboard libnotify
	grim slurp satty brightnessctl playerctl pavucontrol
	networkmanager bluez bluez-utils upower power-profiles-daemon
	pipewire pipewire-pulse wireplumber
)
ARCH_TOOLS=(python stow git zsh tmux curl wget unzip tar gzip gcc make)
ARCH_NVIM=(neovim ripgrep fd nodejs npm python-pip go luarocks tree-sitter-cli imagemagick ttf-jetbrains-mono-nerd)
ARCH_DOTNET_JAVA=(dotnet-sdk jdk-openjdk)
ARCH_RUST=(rustup)

# Ubuntu/Debian: se instalan los que existan; los demás se reportan.
DEB_DESKTOP=(
	hyprland hyprlock hyprsunset hyprpicker xdg-desktop-portal-hyprland polkit-kde-agent-1
	quickshell libqt6svg6 qt6-wayland adwaita-icon-theme
	waybar kitty chromium-browser awww cliphist wl-clipboard libnotify-bin
	grim slurp satty brightnessctl playerctl pavucontrol
	network-manager bluez upower power-profiles-daemon
	pipewire pipewire-pulse wireplumber
)
DEB_TOOLS=(python3 stow git zsh tmux curl wget unzip tar gzip gcc make build-essential)
DEB_NVIM=(ripgrep fd-find nodejs npm python3-pip python3-venv golang-go luarocks imagemagick fonts-jetbrains-mono)
DEB_DOTNET_JAVA=(dotnet-sdk-8.0 openjdk-21-jdk)
DEB_RUST=(rustup)

# ---------- instalación de paquetes ----------
install_arch() {
	local pkgs=("${ARCH_DESKTOP[@]}" "${ARCH_TOOLS[@]}" "${ARCH_NVIM[@]}" "${ARCH_RUST[@]}")
	((WITH_DOTNET_JAVA)) && pkgs+=("${ARCH_DOTNET_JAVA[@]}")
	as_root pacman -S --needed --noconfirm "${pkgs[@]}"
}

deb_available() {
	local cand
	cand="$(apt-cache policy "$1" 2>/dev/null | awk '/Candidate:/ {print $2}')"
	[[ -n "$cand" && "$cand" != "(none)" ]]
}

install_debian() {
	as_root apt-get update
	local want=("${DEB_DESKTOP[@]}" "${DEB_TOOLS[@]}" "${DEB_NVIM[@]}" "${DEB_RUST[@]}")
	((WITH_DOTNET_JAVA)) && want+=("${DEB_DOTNET_JAVA[@]}")

	local ok=() p
	for p in "${want[@]}"; do
		if deb_available "$p"; then ok+=("$p"); else MISSING+=("$p"); fi
	done
	as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "${ok[@]}"

	# fd se llama fdfind en Debian/Ubuntu: telescope espera `fd`
	if have fdfind && ! have fd; then
		run mkdir -p "$HOME/.local/bin"
		run ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
	fi
	install_debian_extras
}

# tree-sitter-cli y un neovim reciente (la config usa la API nueva de treesitter, nvim >= 0.11)
install_debian_extras() {
	if have npm && ! have tree-sitter; then
		try as_root npm install -g tree-sitter-cli
	fi

	local need="0.11" cur=""
	have nvim && cur="$(nvim --version | awk 'NR==1 {sub(/^v/, "", $2); print $2}')"
	if [[ -z "$cur" ]] || [[ "$(printf '%s\n%s\n' "$need" "$cur" | sort -V | head -n1)" != "$need" ]]; then
		info "neovim ${cur:-no instalado}: se necesita >= $need, instalo la versión oficial en /opt/nvim"
		local arch tarball
		case "$(uname -m)" in
			x86_64) arch=x86_64 ;;
			aarch64|arm64) arch=arm64 ;;
			*) warn "arquitectura sin binario oficial de neovim: $(uname -m)"; return 0 ;;
		esac
		tarball="nvim-linux-${arch}.tar.gz"
		try curl -fL -o "/tmp/$tarball" "https://github.com/neovim/neovim/releases/latest/download/$tarball"
		if ((DRY_RUN)) || [[ -f "/tmp/$tarball" ]]; then
			as_root rm -rf /opt/nvim
			as_root mkdir -p /opt/nvim
			as_root tar -xzf "/tmp/$tarball" -C /opt/nvim --strip-components=1
			as_root ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
		fi
	fi
}

install_packages() {
	step "Paquetes ($DISTRO_NAME)"
	case "$DISTRO" in
		arch) install_arch ;;
		debian) install_debian ;;
	esac
}

# ---------- servicios ----------
enable_services() {
	step "Servicios (NetworkManager, bluetooth, power-profiles-daemon)"
	local s
	for s in NetworkManager bluetooth power-profiles-daemon; do
		if systemctl list-unit-files "$s.service" 2>/dev/null | grep -q "$s.service"; then
			try as_root systemctl enable --now "$s"
		else
			warn "servicio no encontrado: $s"
		fi
	done
}

# ---------- zsh y oh-my-zsh ----------
setup_zsh() {
	step "zsh y oh-my-zsh"
	if [[ -d "$HOME/.oh-my-zsh" ]]; then
		info "oh-my-zsh ya está instalado"
	else
		# clon directo (sin ejecutar el instalador remoto): el .zshrc lo trae este repo
		try git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
	fi

	local zsh_path
	zsh_path="$(command -v zsh || true)"
	if [[ -z "$zsh_path" ]]; then
		((DRY_RUN)) && { info "zsh se instalaría en el paso de paquetes"; return 0; }
		warn "zsh no está instalado; no se puede cambiar el shell"; return 0
	fi
	if [[ "$(getent passwd "$USER" | cut -d: -f7)" == "$zsh_path" ]]; then
		info "zsh ya es tu shell"
	else
		grep -qx "$zsh_path" /etc/shells || as_root sh -c "echo '$zsh_path' >> /etc/shells"
		info "cambiando tu shell a zsh (puede pedir tu contraseña)"
		try chsh -s "$zsh_path"
	fi
}

# ---------- stow (con respaldo de lo que estorba) ----------
stow_cmd() { stow -d "$DOTFILES" -t "$HOME" "$@"; }

backup_conflicts() {
	local pkg="$1" out target
	# stow -n no cambia nada: solo reporta lo que choca. Dos formatos de mensaje:
	#   cannot stow <origen> over existing target <ruta> since neither a link nor a directory ...
	#   existing target is not owned by stow: <ruta>
	out="$(stow_cmd -n -v "$pkg" 2>&1 || true)"
	while IFS= read -r target; do
		[[ -n "$target" ]] || continue
		if [[ -e "$HOME/$target" || -L "$HOME/$target" ]]; then
			info "respaldo: ~/$target -> ~/$target.bak-$STAMP"
			run mv "$HOME/$target" "$HOME/$target.bak-$STAMP"
		fi
	done < <(
		sed -nE \
			-e 's/.*over existing target (.+) since .*/\1/p' \
			-e 's/.*existing target is not owned by stow: (.+)$/\1/p' <<<"$out"
	)
}

stow_packages() {
	step "Aplicar configs con stow (${STOW_PACKAGES[*]})"
	have stow || { ((DRY_RUN)) && { info "stow se instalaría en el paso de paquetes"; return 0; }; die "falta stow"; }
	local pkg pass
	for pkg in "${STOW_PACKAGES[@]}"; do
		[[ -d "$DOTFILES/$pkg" ]] || { warn "no existe el paquete $pkg"; continue; }
		for pass in 1 2 3; do
			backup_conflicts "$pkg"
			((DRY_RUN)) && break
			stow_cmd -n "$pkg" >/dev/null 2>&1 && break
		done
		info "stow $pkg"
		try stow_cmd -R "$pkg"
	done
}

# ---------- resto de la configuración ----------
setup_tmux() {
	step "tmux: tpm y plugins"
	if [[ -d "$HOME/.tmux/plugins/tpm" ]]; then
		info "tpm ya está instalado"
	else
		try git clone --depth 1 https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
	fi
	if [[ -x "$HOME/.tmux/plugins/tpm/bin/install_plugins" ]]; then
		try "$HOME/.tmux/plugins/tpm/bin/install_plugins"
	fi

	# despell: nombre de los procesos en la barra de tmux
	if have cargo || have rustup; then
		have rustup && try rustup default stable
		try cargo install despell
	else
		warn "no hay cargo/rustup: instala rust y ejecuta 'cargo install despell' (lo usa tmux)"
	fi
}

setup_nvim() {
	step "Neovim: plugins"
	if have nvim; then
		try nvim --headless "+Lazy! sync" +qa
		info "Dentro de nvim ejecuta una vez :MasonInstall (la lista está en el README, sección Neovim)"
	else
		warn "nvim no está instalado; se omiten los plugins"
	fi
}

setup_desktop_state() {
	step "Tema y carpeta de fondos"
	run mkdir -p "$HOME/Pictures/Wallpaper" "$HOME/.local/state/quickshell"
	if [[ -x "$HOME/.local/bin/theme-apply" ]] || ((DRY_RUN)); then
		try "$HOME/.local/bin/theme-apply" kanagawa-dragon --no-reload
	else
		warn "theme-apply no quedó instalado (revisa el paso de stow del paquete theme)"
	fi
}

check_fonts() {
	step "Fuentes"
	local fonts=""
	have fc-list && fonts="$(fc-list 2>/dev/null || true)"
	if grep -qi "SFMono Nerd" <<<"$fonts" && grep -qi "SF Pro" <<<"$fonts"; then
		info "SF Pro y SFMono Nerd Font instaladas"
	else
		warn "faltan las fuentes SF Pro y SFMono Nerd Font (no se pueden descargar automáticamente): copia los .otf/.ttf a ~/.local/share/fonts/ y ejecuta 'fc-cache -f'"
	fi
}

summary() {
	step "Resumen"
	if ((${#MISSING[@]})); then
		printf '%s  Paquetes que NO existen en los repos de %s (instálalos a mano o compílalos):%s\n' "$c_yellow" "$DISTRO_NAME" "$c_reset"
		printf '    - %s\n' "${MISSING[@]}"
		info "Hyprland 0.57+ con config en Lua, Quickshell y awww son indispensables para el escritorio."
	fi
	if ((${#WARNINGS[@]})); then
		printf '%s  Avisos:%s\n' "$c_yellow" "$c_reset"
		printf '    - %s\n' "${WARNINGS[@]}"
	fi
	if ((DRY_RUN)); then
		info "Fue una simulación (--dry-run): no se cambió nada."
	else
		printf '%s  Listo.%s Cierra sesión y entra de nuevo (para el shell zsh) y elige un fondo con SUPER+W.\n' "$c_green" "$c_reset"
		info "Detalles y comprobaciones: README.md"
	fi
}

# ---------- main ----------
main() {
	detect_distro
	step "Dotfiles en $DOTFILES"
	info "Sistema: $DISTRO_NAME  |  Usuario: $USER  |  HOME: $HOME"
	((DRY_RUN)) && info "Modo simulación: no se ejecuta nada"
	[[ "$DISTRO" == debian ]] && info "Ubuntu/Debian: puede que Hyprland, Quickshell y otros no estén en los repos (se reportará al final)."

	confirm "¿Continuar con la instalación?" || { echo "Cancelado."; exit 0; }

	((SKIP_PACKAGES)) || install_packages
	((SKIP_PACKAGES)) || enable_services
	setup_zsh
	stow_packages
	setup_tmux
	setup_nvim
	setup_desktop_state
	check_fonts
	summary
}

main
