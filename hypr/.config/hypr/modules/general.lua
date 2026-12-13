local vars = require("modules.vars")

hl.config({
	binds = {
		drag_threshold = 10,
	},

	decoration = {
		rounding = 4,
		rounding_power = 10,
		inactive_opacity = 0.9,
	},

	general = {
		border_size = 0,
		gaps_in = vars.gaps,
		gaps_out = vars.gaps,
		resize_on_border = true,
	},

	input = {
		touchpad = {
			natural_scroll = true,
		},
	},

	misc = {
		disable_hyprland_logo = true,
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})
