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

-- Amber (Rex plugin manager)
local amber_lua = (os.getenv("HOME") or "") .. "/.local/share/rex/amber/amber.lua"
local amber_fh = io.open(amber_lua, "r")
if amber_fh then
	amber_fh:close()
	dofile(amber_lua).setup({
		plugins = {
			{ "rawnly/smart-splits-backend-rex", main = "smart-splits-rex" },
		},
	})
end

-- rex-quickselect: Amber のモジュール解決に合わないため手動ロード
-- （リポジトリに rex/ エントリができたら移行）
