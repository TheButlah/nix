-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This table will hold the configuration.
local config = {}

-- In newer versions of wezterm, use the config_builder which will
-- help provide clearer error messages
if wezterm.config_builder then
	config = wezterm.config_builder()
end

if package.config:sub(1, 1) == '\\' then
	-- We are on windows
	config.default_domain = "WSL:Ubuntu-20.04"
end

-- config.window_decorations = "RESIZE | INTEGRATED_BUTTONS"
config.window_decorations = "NONE"
config.enable_tab_bar = false

config.window_padding = { left = 0, right = 0, top = "0.2cell", bottom = "0.2cell" }
config.font_size = 15.0
config.font = wezterm.font("MesloLGM Nerd Font", { weight = "Regular" })

config.window_background_opacity = 0.95
-- Match Alacritty's transparent_background_colors for application backgrounds.
config.text_background_opacity = config.window_background_opacity
config.colors = {
    foreground = "#d8d8d8",
    background = "#181818",
}

config.audible_bell = "Disabled"
config.window_close_confirmation = "NeverPrompt"

config.keys = {
	-- Currently, F20 appears to be bugged, so this config doesn't take affect.
	{
		key = 'F20',
		action = wezterm.action.Nop,
	},
	{
		key = 'F10',
		action = wezterm.action.Nop,
	},
}

-- and finally, return the configuration to wezterm
return config
