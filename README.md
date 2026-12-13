# dotfiles

Mi configuración de Arch + Hyprland, organizada para usar con [GNU Stow](https://www.gnu.org/software/stow/).
Cada carpeta es un paquete que replica la estructura de `$HOME`.

## Paquetes

| Paquete | Contenido |
|---------|-----------|
| `hypr` | Hyprland (config en Lua con módulos), hyprlock |
| `quickshell` | Paneles flotantes en QML: lanzador, portapapeles, energía, fondos, temas, red/bluetooth y notificaciones (servidor propio) |
| `theme` | Temas (`~/.config/theme/themes/*.json`), plantillas y el script `theme-apply` |
| `waybar` | Barra superior |
| `kitty` | Terminal (la paleta la genera `theme-apply`; la fuente va en `fonts/`) |
| `nvim` | Neovim con lazy.nvim |
| `zsh` | `~/.zshrc` (oh-my-zsh, fnm, pyenv, pnpm, go) |
| `tmux` | `~/.tmux.conf` (tpm y plugins) |

Los pendientes están en [`TODO.md`](TODO.md).

## Instalación automática

```sh
git clone <url> ~/dotfiles
cd ~/dotfiles
./install.sh --dry-run     # simulación: muestra lo que haría sin cambiar nada
./install.sh               # instala todo (pide confirmación)
```

Opciones: `--yes` (sin preguntas), `--with-dotnet-java` (C# y Java en nvim), `--skip-packages` (solo shell, stow y ajustes).

El script detecta **Arch Linux** o **Ubuntu/Debian** y hace, en orden: paquetes, servicios, zsh + oh-my-zsh (y cambia tu shell), stow
de todos los paquetes (lo que estorba se mueve a `*.bak-<fecha>`), tpm y plugins de tmux, `despell`, plugins de nvim y el tema inicial.
No puede instalar las fuentes SF Pro y SFMono Nerd Font: las revisa y te avisa.

En **Arch** todo está en los repos oficiales. En **Ubuntu** Hyprland, Quickshell, awww y otros no suelen estar en los repos:
el script instala lo que exista y al final lista lo que falta para instalarlo a mano. Sin Hyprland 0.57+ y Quickshell el escritorio no funciona;
la parte de terminal (zsh, tmux, nvim, kitty) sí. El soporte de Ubuntu no está probado en una máquina real.

Lo que sigue es lo mismo, paso a paso y a mano.

## Instalación desde cero

Pensado para Arch Linux. Todos los paquetes de abajo están en los repos oficiales (`core` y `extra`).

### 1. Paquetes del sistema

```sh
sudo pacman -S --needed \
  hyprland hyprlock hyprsunset hyprpicker xdg-desktop-portal-hyprland polkit-kde-agent \
  quickshell qt6-svg qt6-wayland adwaita-icon-theme \
  waybar kitty chromium awww cliphist wl-clipboard libnotify \
  grim slurp satty brightnessctl playerctl pavucontrol \
  networkmanager bluez bluez-utils upower power-profiles-daemon \
  pipewire pipewire-pulse wireplumber \
  python stow git zsh tmux
```

| Paquete | Para qué |
|---------|----------|
| `hyprland`, `hyprlock`, `hyprsunset`, `hyprpicker` | Compositor, bloqueo, filtro de luz azul y selector de color |
| `xdg-desktop-portal-hyprland`, `polkit-kde-agent` | Capturas/compartir pantalla y ventana de autenticación |
| `quickshell`, `qt6-svg`, `qt6-wayland` | Todos los paneles (QML). `qt6-svg` dibuja los íconos SVG |
| `adwaita-icon-theme` | Íconos de las notificaciones (Quickshell arranca con `QS_ICON_THEME=Adwaita`) |
| `waybar` | Barra superior |
| `kitty`, `chromium` | Terminal y navegador (atajos `ALT+SHIFT+RETURN` y `SUPER+1`) |
| `awww` | Fondos de pantalla (daemon y selector `SUPER+W`) |
| `cliphist`, `wl-clipboard` | Historial del portapapeles (`SUPER+V`) |
| `libnotify` | `notify-send`: lo usa el aviso de batería baja |
| `grim`, `slurp`, `satty` | Capturas de pantalla y anotación |
| `brightnessctl`, `playerctl`, `pavucontrol` | Brillo, multimedia y control de audio |
| `networkmanager` | Wi-Fi (panel `SUPER+N`; el botón "Ajustes" abre `nmtui`) |
| `bluez`, `bluez-utils` | Bluetooth (el botón "Ajustes" abre `bluetoothctl`) |
| `upower` | Nivel de batería para los avisos de 25 % y 15 % |
| `power-profiles-daemon` | Módulo de perfiles de energía de waybar |
| `pipewire`, `pipewire-pulse`, `wireplumber` | Audio (`wpctl`, `pw-play` para el sonido de notificaciones) |
| `python` | Lo necesita `theme-apply` |
| `stow`, `git`, `zsh`, `tmux` | Instalar las configs, repo, shell y multiplexor |

Los paquetes de Neovim y tmux están en sus secciones más abajo.

### 2. Servicios

```sh
sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon
```

`upower` se activa solo por D-Bus cuando hace falta.

### 3. Fuentes (instalación manual)

No están en los repos oficiales: **SF Pro** (Text y Display) y **SFMono Nerd Font**.
Las usan kitty, waybar y todos los paneles. Copia los `.otf`/`.ttf` a `~/.local/share/fonts/` y ejecuta:

```sh
fc-cache -f
fc-list | grep -E "SF Pro Text|SFMono Nerd"   # comprobar que aparecen
```

Los íconos de la interfaz son glifos de SFMono Nerd Font; sin ella verás cuadros vacíos.

### 4. Clonar y aplicar las configs

```sh
git clone <url> ~/dotfiles
cd ~/dotfiles
stow hypr waybar kitty nvim zsh tmux quickshell theme
```

Si ya existe una config en `~/.config/<programa>` (o `~/.zshrc`, `~/.tmux.conf`), muévela o bórrala antes: `stow` no sobrescribe archivos.

`stow theme` instala el script `~/.local/bin/theme-apply`; comprueba que `~/.local/bin` esté en tu `PATH` (el `.zshrc` ya lo agrega).

### 5. Primer arranque

```sh
mkdir -p ~/Pictures/Wallpaper      # el selector de fondos lee esta carpeta (jpg, png, webp)
cp /ruta/a/tus/fondos/* ~/Pictures/Wallpaper/
theme-apply kanagawa-dragon        # genera ~/.local/state/theme/ (colores de kitty, waybar, tmux, hyprlock, nvim y Quickshell)
```

Inicia sesión en Hyprland. El arranque (`modules/startup.lua`) lanza solo waybar, Quickshell, hyprsunset, `awww-daemon`, el historial del portapapeles y el agente polkit.

La primera vez no hay fondo: ábrelo con `SUPER + W` y elige uno. Desde entonces `awww restore` lo recuerda.

Si usas un monitor distinto de `eDP-1`, edita `modules/monitors.lua`.

### 6. Comprobar que todo funciona

| Prueba | Debería pasar |
|--------|---------------|
| `qs ipc show` | Lista el objeto `panels` y `notifs` (Quickshell corriendo) |
| `notify-send "hola" "prueba"` | Aparece un aviso arriba a la derecha |
| `SUPER + T`, elegir otro tema | Cambian kitty, waybar, tmux, nvim y los paneles |
| `ALT + P` | Se abre el lanzador de aplicaciones |

Si no hay ningún servidor de notificaciones (otro como `dunst` o `mako`) corriendo, Quickshell toma el nombre `org.freedesktop.Notifications`. Si otro ya lo tiene, ciérralo o desinstálalo.

## Paneles y temas

| Atajo | Panel |
|-------|-------|
| `ALT + P` | Lanzador de aplicaciones |
| `SUPER + V` | Historial del portapapeles (Shift+Supr borra una entrada) |
| `SUPER + ESCAPE` | Menú de energía |
| `SUPER + W` | Selector de fondos |
| `SUPER + T` | Selector de temas |
| `SUPER + N` | Red y Bluetooth |
| `SUPER + SHIFT + N` | Centro de notificaciones |
| `SUPER + CTRL + N` | Activar/desactivar No molestar |

Los paneles también se controlan con `qs ipc call panels toggle <power|wallpapers|themes|network|notifications|launcher|clipboard>`
y `qs ipc call panels openTab network <0|1>` (0 Wi-Fi, 1 Bluetooth). Más detalles en [`quickshell/.config/quickshell/README.md`](quickshell/.config/quickshell/README.md).

**Temas**: Kanagawa Dragon, Kanagawa Wave, Catppuccin Macchiato, Gruvbox Dark y Nord.
`theme-apply <id>` regenera los colores de kitty, waybar, tmux, hyprlock, nvim y Quickshell
en `~/.local/state/theme/` (fuera del repo) y recarga lo que está abierto. `theme-apply --list` muestra los disponibles.
Para agregar un tema, copia un JSON de `theme/.config/theme/themes/` y cambia los colores; hyprlock lo toma la próxima vez que se abre.

## Neovim

Se instala aparte de los paquetes de escritorio:

```sh
sudo pacman -S --needed neovim git ripgrep fd gcc make unzip curl wget tar gzip \
  nodejs npm python python-pip go luarocks tree-sitter-cli imagemagick \
  wl-clipboard tmux dotnet-sdk jdk-openjdk ttf-jetbrains-mono-nerd
```

| Paquete | Para qué |
|---------|----------|
| `git`, `curl`, `wget`, `unzip`, `tar`, `gzip`, `gcc`, `make` | Descargar y compilar plugins y paquetes de Mason |
| `ripgrep`, `fd` | Telescope (live grep y búsqueda de archivos) |
| `tmux` | `vim-tmux-navigator` |
| `nodejs`, `npm` | prettier, eslint, ts, pyright y Copilot |
| `python`, `python-pip` | flake8 y autoflake |
| `go` | gopls y golangci-lint |
| `luarocks` | luacheck |
| `tree-sitter-cli` | Compilar parsers de treesitter |
| `imagemagick` | `image.nvim` |
| `wl-clipboard` | Portapapeles (`clipboard = unnamedplus`) |
| `dotnet-sdk` | `roslyn.nvim` (C#) y csharpier |
| `jdk-openjdk` | `jdtls` (Java) |

Si no usas C# o Java, puedes omitir `dotnet-sdk` y `jdk-openjdk`.

### Primera vez dentro de nvim

La config no tiene `ensure_installed`, así que Mason no instala nada solo. Ejecuta:

```vim
:MasonInstall autoflake clangd docker-language-server eslint-lsp flake8 golangci-lint gopls htmlhint html-lsp hyprls luacheck lua-language-server prettier prettierd pyright stylelint stylua tailwindcss-language-server typescript-language-server
```

Opcionales: `csharpier`, `jdtls` y `roslyn`.

Los parsers de treesitter se compilan solos la primera vez. Copilot se autentica con `:Copilot auth`.

### Probar la config sin hacer stow

```sh
mkdir -p ~/.local/share/nvim-test-cfg
ln -sfn ~/dotfiles/nvim/.config/nvim ~/.local/share/nvim-test-cfg/nvim
XDG_CONFIG_HOME=~/.local/share/nvim-test-cfg nvim
```

Usa los mismos plugins que tu nvim normal, y el `lazy-lock.json` se escribe en el repo.

## tmux

```sh
sudo pacman -S --needed tmux
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
cargo install despell
```

`despell` (nombre de los procesos en la barra) se instala con cargo en `~/.cargo/bin`,
que `~/.zshrc` ya agrega al `PATH`. Necesita `rustup` con un toolchain instalado.

Dentro de tmux, instala los plugins con `prefix + I` (el prefix es `Alt + q`).
Los plugins viven en `~/.tmux/plugins/` y no se guardan en el repo.

## Shell

`~/.zshrc` usa oh-my-zsh, `fnm`, `pyenv` y `pnpm`, que no están en pacman. Instálalos aparte; el archivo solo carga los que existan.
Instala oh-my-zsh con su script oficial y cambia el shell con `chsh -s /usr/bin/zsh`.

## Solución de problemas

- **Un panel no abre**: revisa que Quickshell corra (`pgrep -x quickshell`) y mira el log con `qs log`.
- **Aviso "built against Qt 6.12.0 but the system has updated"**: Quickshell se compiló con otra versión de Qt. Si aparecen cierres, reinstala o actualiza el paquete `quickshell`.
- **Íconos como cuadros vacíos**: falta SFMono Nerd Font (paso 3).
- **Notificaciones no llegan**: otro servidor tiene el nombre D-Bus (`busctl --user list | grep Notifications`).
- **Los colores no cambian al elegir un tema**: ejecuta `theme-apply` en una terminal y revisa el error.
