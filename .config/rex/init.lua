---@diagnostic disable: undefined-global

require("keys")
require("actions.gwq")
require("actions.lazygit")
-- rex-quickselect (ghq/github.com/fuchami/rex-quickselect)
dofile((os.getenv("HOME") or "") .. "/ghq/github.com/fuchami/rex-quickselect/init.lua")

-- nvim-osc7577
-- Program Resume (OSC 7577): trust nvim-osc7577's resume command, `nvim -S <session file>`.
local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
rex.set("resume.trust", {
	nvim = {
		command = { "nvim", "-S", rex.match.under(state .. "/nvim/osc7577") },
		flags = { ["-S"] = { "drop", values = 1 } },
	},
})

-- smart-splits-backend-rex
local data = os.getenv("XDG_DATA_HOME") or ((os.getenv("HOME") or "") .. "/.local/share")
local smart_splits = data .. "/nvim/lazy/smart-splits-backend-rex"
local ss_ok, ss_err = pcall(function()
	dofile(smart_splits .. "/rex/lua/smart-splits-rex/init.lua").setup({})
end)
if not ss_ok then
	rex.log("warn", "smart-splits-backend-rex not loaded: " .. tostring(ss_err))
end

-- reviewr.nvim
local reviewr_plugin = data .. "/nvim/lazy/reviewr.nvim"
local reviewr_ok, reviewr_err = pcall(function()
	dofile(reviewr_plugin .. "/rex/reviewr/init.lua").setup()
end)
if not reviewr_ok then
	rex.log("warn", "reviewr not loaded: " .. tostring(reviewr_err))
end
