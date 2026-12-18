-- leaf_toggle: 右サイドバーの leaf を開く・フォーカス・非表示
---@diagnostic disable: undefined-global, undefined-field

local dir = debug.getinfo(1, "S").source:match("^@?(.*/)") or "./"
local sidebar = dofile(dir .. "_sidebar.lua")

return {
	category = "Tools",
	actions = {
		{
			name = "leaf_toggle",
			title = "Leaf: 右サイドバーをトグル",
			description = "leaf を右サイドバーで開く。command 省略時は leaf open（最近の文書ピッカー）、pr / browser を指定できる。",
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
					label = "leaf-" .. words[1],
					command = command,
					cwd = sidebar.cwd(ctx),
				})
			end,
		},
	},
}
