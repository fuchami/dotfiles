-- nvim_sidebar: 右サイドバーの Neovim を開く・フォーカス・非表示
---@diagnostic disable: undefined-global, undefined-field

local dir = debug.getinfo(1, "S").source:match("^@?(.*/)") or "./"
local sidebar = dofile(dir .. "_sidebar.lua")

return {
	category = "Tools",
	actions = {
		{
			name = "nvim_sidebar",
			title = "Neovim: 右サイドバーをトグル",
			run = function(ctx)
				return sidebar.toggle(ctx, {
					label = "nvim-sidebar",
					command = { "nvim" },
					cwd = sidebar.cwd(ctx),
				})
			end,
		},
	},
}
