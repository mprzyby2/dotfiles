-- Change the default Omarchy look'n'feel.

-- https://wiki.hypr.land/Configuring/Basics/Variables/#general
hl.config({
	general = {
		border_size = 1,
		gaps_in = 2,
		gaps_out = 3,
	},
})

-- https://wiki.hypr.land/Configuring/Basics/Variables/#decoration
hl.config({
	decoration = {
		-- Use round window corners.
		rounding = 19,

		-- Dim unfocused windows.
		dim_inactive = false,
		dim_strength = 0.12,
	},
})

-- https://wiki.hypr.land/Configuring/Basics/Variables/#animations
-- hl.config({
--   animations = {
--     -- Disable all animations.
--     enabled = false,
--   },
-- })

-- Make window open/close animations more noticeable than Omarchy's default
-- (popin 87%, i.e. only a 13% size change).
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "easeOutQuint", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 3, bezier = "linear", style = "slide" })

-- Native, smooth focus-change highlight: fade the newly inactive/active
-- window's opacity in and out, on top of the existing border color
-- animation.
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 4, bezier = "easeInOutCubic" })

-- hyprfocus plugin (hyprwm/hyprland-plugins): slide the focused window on
-- focus change, instead of the choppier shrink animation.
-- hl.config({
-- 	plugin = {
-- 		hyprfocus = {
-- 			enable = true,
-- 			animate_floating = true,
-- 			keyboard_focus_animation = "slide",
-- 			mouse_focus_animation = "slide",
-- 			slide_height = 3,
-- 		},
-- 	},
-- })
-- hl.animation({ leaf = "hyprfocusIn", enabled = true, speed = 2, bezier = "easeInOutCubic" })
-- hl.animation({ leaf = "hyprfocusOut", enabled = true, speed = 2, bezier = "easeInOutCubic" })

-- https://wiki.hypr.land/Configuring/Basics/Variables/#layout
-- hl.config({
--   layout = {
--     -- Avoid overly wide single-window layouts on wide screens.
--     single_window_aspect_ratio = { 1, 1 },
--   },
-- })

-- https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/
-- hl.config({
--   scrolling = {
--     -- See only one column per screen instead of two.
--     column_width = 0.97,
--   },
-- })

-- Opt another application in to Omarchy's standard transparency.
-- Find its class with: hyprctl clients
-- o.transparent_window("my-app")
-- o.transparent_window("my-app", "0.9 0.85") -- Custom active/inactive opacity.
