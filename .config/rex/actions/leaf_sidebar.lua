-- leaf_sidebar: 右サイドバーのleafを開く・フォーカス・非表示
---@diagnostic disable: undefined-global, undefined-field

local sidebar = require("actions._sidebar")
local util = require("actions._util")

return {
	category = "Tools",
	actions = {
		{
			name = "leaf_sidebar",
			title = "Leaf: 右サイドバーをトグル",
			description = "leafを右サイドバーで開く。command省略時はleaf open(最近の文書ピッカー)、prやbrowserを指定できる。",
			args = { command = "string?" },
			run = function(ctx, args)
				local command = { "leaf" }
				local subcommand

				for w in ((args and args.command or ""):gmatch("%S+")) do
					command[#command + 1] = w
					subcommand = subcommand or w
				end

				if not subcommand then
					subcommand = "open"
					command[#command + 1] = subcommand
				end

				return sidebar.toggle(ctx, {
					label = sidebar.LEAF_LABEL_PREFIX .. subcommand,
					command = command,
					cwd = util.cwd(ctx),
				})
			end,
		},
	},
}
