-- lazygit: フローティングペインで開く
---@diagnostic disable: undefined-field

local util = require("actions._util")

---@type RexAction[]
local actions = {
	{
		name = "lazygit_popup",
		title = "lazygit: フローティングペインで開く",
		run = function(ctx)
			-- 同じセッションにlazygitが既に開いていれば何もしない
			local view = rex.session.view({ session_id = ctx.session_id }) or {}
			if util.find_block(view, "lazygit") then
				return
			end

			local cwd = util.cwd(ctx)

			-- アクションはMacアプリ側で動くことがあり、rex.execはクライアント側PATH・HOMEになる。
			-- git判定とyadm起動はセッション側ホストのシェルに任せる。
			local command = {
				"sh",
				"-c",
				[[
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	exec lazygit
fi
case "$PWD" in
	"$HOME"|"$HOME"/*) exec yadm enter lazygit ;;
esac
exec lazygit
]],
			}

			return rex.session.new_layer({
				session_id = ctx.session_id,
				bounds = { x = 0.05, y = 0.05, w = 0.9, h = 0.9 },
				focus = true,
				layout = rex.layout.block({
					flavor = "com.superlogical.terminal.shell",
					label = "lazygit",
					options = {
						command = command,
						cwd = cwd,
					},
				}),
			})
		end,
	},
}

return { category = "Tools", actions = actions }
