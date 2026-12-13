-- Default: tile all windows
hl.window_rule({
	match = { class = ".*" },
	tile = true,
})

hl.window_rule({
	match = { class = "com.gabm.satty" },
	float = true,
	size = { 800, 800 }, -- O también se acepta como string: size = "800 800"
})

hl.window_rule({
	match = { class = "org.pulseaudio.pavucontrol" },
	float = true,
	size = { 500, 500 },
})

-- Opacidad de aplicaciones
hl.window_rule({
	match = { class = "Spotify" },
	opacity = "0.9 0.9 0.9", -- Activo / Inactivo / Pantalla completa
})

hl.window_rule({
	match = { class = "chromium" },
	opacity = "1 1",
})
