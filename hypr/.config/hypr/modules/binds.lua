local vars = require("modules.vars")

-- [[ MAIN BINDS ]] --

hl.bind("ALT + SHIFT + RETURN", hl.dsp.exec_cmd(vars.terminal))
hl.bind("SUPER + 1", hl.dsp.exec_cmd(vars.browser))
hl.bind("ALT + P", hl.dsp.exec_cmd("qs ipc call panels toggle launcher"))
hl.bind("ALT + SHIFT + C", hl.dsp.window.kill())
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind("switch:on:Lid Switch", hl.dsp.exec_cmd("hyprlock"))

-- [[ WORKSPACES ]] --

for i = 0, 9, 1 do
	hl.bind("ALT + " .. i, hl.dsp.focus({ workspace = i }))
	hl.bind("ALT + SHIFT + " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- [[ WINDOW MANAGER ]] --

local movements = {
	h = { dir = "l", res = { -10, 0 } },
	l = { dir = "r", res = { 10, 0 } },
	j = { dir = "d", res = { 0, 10 } },
	k = { dir = "u", res = { 0, -10 } },
}

for key, data in pairs(movements) do
	hl.bind("ALT + " .. key, hl.dsp.focus({ direction = data.dir }))
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ direction = data.dir }))
	hl.bind(
		"ALT + SHIFT + " .. key,
		hl.dsp.window.resize({
			x = data.res[1],
			y = data.res[2],
			relative = true,
		}),
		{
			repeating = true,
		}
	)
end

-- [[ WINDOW DISPLAY ]] --

hl.bind("SUPER + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind("ALT + RETURN", hl.dsp.window.fullscreen())
hl.bind("F11", hl.dsp.window.fullscreen())
hl.bind("F12", hl.dsp.window.fullscreen_state({ action = "toggle", client = 1, internal = 1 }))

hl.bind("ALT + mouse:272", hl.dsp.window.drag())
hl.bind("ALT + mouse:273", hl.dsp.window.resize())

-- [[ SPECIAL WORKSPACE ]] --

hl.bind("SUPER + S", hl.dsp.workspace.toggle_special({ workspace = "special" }))
hl.bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special", follow = false }))

-- [[ POWER TOYS ]] --

hl.bind("SUPER + SHIFT + T", hl.dsp.window.pin())
hl.bind("SUPER + SHIFT + C", hl.dsp.exec_cmd("hyprpicker -a"))
-- Menú de portapapeles junto al cursor (se voltea si no cabe abajo/der)
hl.bind("SUPER + V", hl.dsp.exec_cmd("qs ipc call panels toggle clipboard"))

-- Paneles de Quickshell
hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("qs ipc call panels toggle power"))
hl.bind("SUPER + W", hl.dsp.exec_cmd("qs ipc call panels toggle wallpapers"))
hl.bind("SUPER + T", hl.dsp.exec_cmd("qs ipc call panels toggle themes"))
hl.bind("SUPER + N", hl.dsp.exec_cmd("qs ipc call panels toggle network"))
hl.bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("qs ipc call panels toggle notifications"))
hl.bind("SUPER + CTRL + N", hl.dsp.exec_cmd("qs ipc call notifs toggleDnd"))

-- [[ SPECIAL KEYS ]] --

hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%- -n"), { repeating = true, locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set +5%"), { repeating = true, locked = true })

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ repeating = true, locked = true }
)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true, locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { repeating = true, locked = true })

hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- [[ SCREENSHOTS ]] --

hl.bind(
	"print",
	hl.dsp.exec_cmd(
		[[sh -c 'mkdir -p "$HOME/Pictures/Screenshots" && grim - | satty -f - --copy-command "wl-copy" -o "$HOME/Pictures/Screenshots/%Y%m%d_%H%M%S.png"']]
	)
)
hl.bind(
	"SHIFT + print",
	hl.dsp.exec_cmd(
		[[sh -c 'mkdir -p "$HOME/Pictures/Screenshots" && grim -g "$(slurp -d)" - | satty -f - --copy-command "wl-copy" -o "$HOME/Pictures/Screenshots/%Y%m%d_%H%M%S.png"']]
	)
)
