local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.enable_wayland = false
config.color_scheme = 'Saber Alter'

-- Window
config.window_decorations = "TITLE | RESIZE"
config.window_padding = 
{ left = 15, right = 15, top = 15, bottom = 15 }
config.window_background_opacity = 0.9

-- Tabs
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = true
config.tab_bar_at_bottom = true

-- Font
config.font = wezterm.font 'JetBrains Mono'
config.font_size = 13

-- Keybindings (defined in keys.lua next to this file)
require('keys').apply_to_config(config)

return config
