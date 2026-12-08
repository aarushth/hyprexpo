-- Config for the nested Hyprland started by scripts/run-nested.sh and
-- scripts/dev-watch.sh. It loads the plugin from $HYPREXPO_DEV_SO.
--
-- Controls use ALT and function keys so they don't collide with SUPER binds
-- in the session you launch it from.

local so = os.getenv("HYPREXPO_DEV_SO")
if so then
	hl.plugin.load(so)
end

local terminal = os.getenv("TERMINAL") or "kitty"

hl.config({
	debug = { disable_logs = false },
	cursor = { no_hardware_cursors = 1 },
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
	},
})

hl.bind("ALT + Return", hl.dsp.exec_cmd(terminal))
hl.bind("ALT + Q", hl.dsp.window.close())
hl.bind("ALT + SHIFT + E", hl.dsp.exit())
for i = 1, 9 do
	hl.bind("ALT + " .. i, hl.dsp.focus({ workspace = i }))
	hl.bind("ALT + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- The plugin isn't loaded on the first pass through this file. It reloads the
-- config once it is, and this block runs then.
if hl.plugin.hyprexpo ~= nil then
	hl.config({
		plugin = {
			hyprexpo = {
				gaps_in = 20,
				gaps_out = 20,
				bg_col = "rgb(101010)",
				show_pinned_windows = 0,
				keynav_enable = 1,
				keynav_wrap_h = 1,
				keynav_wrap_v = 1,
				keynav_reading_order = 0,
				tile_rounding = 12,
				tile_rounding_focus = 16,
				tile_rounding_current = 14,
				border_width = 4,
				border_color_current = "rgba(33ccffee) rgba(00ff99ee) 45deg",
				border_color_focus = "rgba(ffdd44ee) rgba(22aaffee) 30deg",
				border_color_hover = "rgb(aabbcc)",
			},
		},
	})

	hl.bind("F10", function()
		hl.plugin.hyprexpo.expo("toggle")
	end)

	-- Escape (cancel_key) and digits 1-9 are handled by the plugin itself.
	hl.define_submap("hyprexpo", function()
		for _, dir in ipairs({ "left", "right", "up", "down" }) do
			hl.bind(dir, function()
				hl.plugin.hyprexpo.kb_focus(dir)
			end)
		end
		hl.bind("TAB", function()
			hl.plugin.hyprexpo.kb_focus("next")
		end)
		hl.bind("SHIFT + TAB", function()
			hl.plugin.hyprexpo.kb_focus("previous")
		end)
		hl.bind("return", function()
			hl.plugin.hyprexpo.kb_confirm()
		end)
		hl.bind("0", function()
			hl.plugin.hyprexpo.kb_selectn(0)
		end)
	end)
end
