-- Normal Setup --

-- hl.monitor({ output = "eDP-1", mode = "1920x1080@144", position = "0x0", scale = 1 })
-- hl.monitor({ output = "", mode = "1920x1080@144", position = "auto", scale = 1 })

-- Docked Setup --

hl.monitor({ output = "eDP-1", mode = "1920x1080@144", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "1920x1080@144", position = "0x0", scale = 1, mirror = "eDP-1" })
