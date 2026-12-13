-- Paneles de Quickshell (namespace "qs-*"): blur de fondo y animación de entrada.
hl.layer_rule({
	name = "quickshell-panels",
	match = { namespace = "^qs-.*" },
	blur = true,
	blur_popups = true,
	ignore_alpha = 0.2,
	animation = "fade",
})
