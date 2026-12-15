-- lazygit: フローティングペインで開く
---@diagnostic disable: undefined-global

---@type RexAction[]
local actions = {
	{
		name = "lazygit_popup",
		title = "lazygit: フローティングペインで開く",
		run = function(ctx)
			-- フォーカス中ペインの実行中プログラムのcwdで開く(取れなければhome)
			local home = os.getenv("HOME") or ""
			local cwd = home
			local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
			if p and p.foreground and p.foreground.cwd then
				cwd = p.foreground.cwd
			end

			-- git管理下か判定。アクション内のexecはサーバーPATH(/usr/bin等)で動き、gitはそこで解決される
			-- 非リポジトリでもrは返る(exit 128・stdout空)ので、rの有無で判定不能と非リポジトリを区別する
			local r = rex.exec({ "git", "-C", cwd, "rev-parse", "--is-inside-work-tree" })
			local in_home = cwd == home or cwd:sub(1, #home + 1) == home .. "/"
			local command = { "lazygit" }
			if r and in_home and not r.stdout:find("true") then
				-- home配下で実リポジトリがない=dotfiles(yadm)。yadmがGIT_WORK_TREE=homeを設定したサブシェルで開く
				command = { "yadm", "enter", "lazygit" }
			end

			rex.session.new_layer({
				session_id = ctx.session_id,
				bounds = { x = 0.05, y = 0.05, w = 0.9, h = 0.9 },
				focus = true,
				layout = rex.layout.block({
					flavor = "com.superlogical.terminal.shell",
					options = {
						command = command,
						cwd = cwd,
					},
				}),
			})
			return true
		end,
	},
}

return { category = "Tools", actions = actions }
