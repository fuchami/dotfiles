-- leaf_sidebar: 右サイドバーのleafを開く・フォーカス・非表示
---@diagnostic disable: undefined-global, undefined-field

local sidebar = require("actions._sidebar")

return {
	category = "Tools",
	actions = {
		{
			name = "leaf_sidebar",
			title = "Leaf: 右サイドバーをトグル",
			description = "leafを右サイドバーで開く。command省略時はleaf open（最近の文書ピッカー）、prやbrowserを指定できる。",
			args = { command = "string?" },
			run = function(ctx, args)
				local words = {}
				for w in ((args and args.command or ""):gmatch("%S+")) do
					words[#words + 1] = w
				end
				if #words == 0 then
					words[1] = "open"
				end
				local command = { "leaf" }
				for _, w in ipairs(words) do
					command[#command + 1] = w
				end
				return sidebar.toggle(ctx, {
					label = sidebar.LEAF_LABEL_PREFIX .. words[1],
					command = command,
					cwd = sidebar.cwd(ctx),
				})
			end,
		},
	},
}
