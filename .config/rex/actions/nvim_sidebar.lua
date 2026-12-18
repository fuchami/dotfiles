-- nvim_sidebar: 右サイドバーのNeovimを開く・フォーカス・非表示
---@diagnostic disable: undefined-global, undefined-field

local sidebar = require("actions._sidebar")

return {
	category = "Tools",
	actions = {
		{
			name = "nvim_sidebar",
			title = "Neovim: 右サイドバーをトグル",
			run = function(ctx)
				return sidebar.toggle(ctx, {
					label = "rex-sidebar:nvim",
					command = { "nvim" },
					cwd = sidebar.cwd(ctx),
				})
			end,
		},
	},
}
