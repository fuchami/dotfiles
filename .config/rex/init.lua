---@diagnostic disable: undefined-global

require("keys")
require("actions.gwq")
require("actions.lazygit")
require("actions.quick_select")

-- nvim-osc7577
-- Program Resume (OSC 7577): trust nvim-osc7577's resume command, `nvim -S <session file>`.
local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
rex.set("resume.trust", {
	nvim = {
		command = { "nvim", "-S", rex.match.under(state .. "/nvim/osc7577") },
		flags = { ["-S"] = { "drop", values = 1 } },
	},
})

-- rex-navigator.nvim
local data = os.getenv("XDG_DATA_HOME") or ((os.getenv("HOME") or "") .. "/.local/share")
local plugin = data .. "/nvim/lazy/rex-navigator.nvim"
local ok, err = pcall(function()
	dofile(plugin .. "/rex/navigator.lua").setup()
end)
if not ok then
	rex.log("warn", "rex-navigator not loaded: " .. tostring(err))
end

-- reviewr.nvim
local reviewr_plugin = data .. "/nvim/lazy/reviewr.nvim"
local reviewr_ok, reviewr_err = pcall(function()
	dofile(reviewr_plugin .. "/rex/reviewr/init.lua").setup()
end)
if not reviewr_ok then
	rex.log("warn", "reviewr not loaded: " .. tostring(reviewr_err))
end
