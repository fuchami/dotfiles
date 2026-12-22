---@diagnostic disable: undefined-global, undefined-field

-- Amber (Rex plugin manager)
---@type AmberModule
local amber = dofile(os.getenv("HOME") .. "/.local/share/rex/amber/amber.lua")
amber.setup({
	plugins = { { import = "plugins" } },
	actions = { { import = "actions" } },
})

-- Program Resume (OSC 7577): trust nvim-osc7577's resume command, `nvim -S <session file>`.
local state = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
rex.set("resume.trust", {
	nvim = {
		command = { "nvim", "-S", rex.match.under(state .. "/nvim/osc7577") },
		flags = { ["-S"] = { "drop", values = 1 } },
	},
})

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: e5746a03d5f5df7c
dofile("/Users/fuchami/.config/rex/plugins/leaf/init.lua").setup({
	bin = { "/Users/fuchami/.local/share/mise/installs/github-deepanshu-mishraa-leaf/latest/leaf" },
})
-- open: idle
-- <<< leaf <<<

-- Custom Keybind
require("keys")
