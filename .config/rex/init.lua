---@diagnostic disable: undefined-global

require("keys")
-- rex-quickselect (ghq/github.com/fuchami/rex-quickselect): Amber 未対応のため手動ロード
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

-- Amber (Rex plugin manager)
---@type AmberModule
local amber = dofile(os.getenv("HOME") .. "/.local/share/rex/amber/amber.lua")
amber.setup({
	plugins = { { import = "plugins" } },
	actions = { { import = "actions" } },
})
