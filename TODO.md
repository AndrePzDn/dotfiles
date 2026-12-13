# Pendientes

## hypr
- [ ] `monitors.lua`: `eDP-1` pide `1920x1080@144` pero la pantalla solo ofrece 60Hz
- [ ] `windowrules.lua`: `tile = true` en `class = ".*"` obliga a tilear diálogos y ventanas emergentes; quitar o restringir
- [ ] Reglas flotantes: polkit, blueman, nm-connection-editor, Picture-in-Picture de Chromium
- [ ] Borrar `hyprland.conf` (config vieja, ya no se usa)
- [ ] `hypridle` (requiere `sudo pacman -S hypridle`): atenuar, bloquear, apagar pantalla, suspender, suspender al cerrar la tapa
- [ ] `binds.lua`: `SUPER + L` abre una instancia de hyprlock por pulsación (`pidof hyprlock || hyprlock`)
- [ ] `binds.lua`: `ALT + 0` va al workspace 0
- [ ] `input`: tap-to-click, disable_while_typing, repetición de teclas
- [ ] `hyprlock`: widgets solo en `eDP-1`; ponerlos en todos los monitores
- [ ] Monitores: elegir perfil normal/docked automáticamente en vez de comentar a mano
- [ ] Capturas al portapapeles y grabación de pantalla

## quickshell / theme
- [ ] Probar Wi-Fi y Bluetooth a fondo: conectar, desconectar, vincular, contraseña nueva (solo se verificó la lectura)
- [ ] Panel de red: `nmcli` ve más redes que la lista de Quickshell
- [ ] Quickshell se compiló con Qt 6.12.0 y el sistema tiene 6.12.1; reconstruir si aparecen cierres
- [ ] hyprlock: verificar que lee `~/.local/state/theme/hyprlock.conf`
- [ ] nvim: `hlchunk` guarda la paleta al cargar; solo se actualiza al reiniciar nvim
- [ ] Aplicar el tema también a Chromium/GTK (hoy no cambia)

## waybar
- [ ] Centralizar la fuente en un solo lugar
- [ ] Dividir el config en módulos (opcional)
- [ ] Subir la opacidad de `@bg_main` si cuesta leer sobre fondos claros

## kitty
- [ ] Opacidad doble con `inactive_opacity` de Hyprland, blur y padding

## tmux
- [ ] Documentar `status-interval 1`: refresca cpu, batería y playerctl cada segundo

## zsh
- [ ] Hoy usa el tema `robbyrussell` y solo el plugin `git`
- [ ] Mover los alias y los PATH a `~/.oh-my-zsh/custom/*.zsh` o a archivos incluidos
- [ ] Activar el `EDITOR` (comentado) con nvim

## repo
- [ ] `~/.gitconfig` (tiene el correo; decidir si el repo es público)
- [ ] Primer commit de los cambios y remoto en GitHub
