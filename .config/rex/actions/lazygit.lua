---@diagnostic disable: undefined-global

-- lazygit: フローティングペインで開く。キーの割り当てはkeys.lua
rex.action({
	name = "lazygit_popup",
	title = "lazygit: フローティングペインで開く",
	category = "Tools",
	run = function(ctx)
		-- フォーカス中ペインの実行中プログラムのcwdで開く(取れなければhome)
		local home = os.getenv("HOME")
		local cwd
		local p = rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
		if p and p.foreground and p.foreground.cwd then
			cwd = p.foreground.cwd
		else
			cwd = home
		end

		-- 判定はサーバープロセス環境で動くので.zshrc由来のPATH等が無い。
		-- clear_envで素の環境を作り、必要最小限のenvを渡す(actions/gwq.luaと同じ)
		local r, werr = rex.exec({ "git", "-C", cwd, "rev-parse", "--is-inside-work-tree" }, {
			clear_env = true,
			env = {
				HOME = home,
				XDG_CONFIG_HOME = home .. "/.config",
				PATH = home .. "/.local/share/mise/shims:/usr/bin:/bin:/usr/sbin:/sbin",
			},
		})
		local command
		if r and r.ok and r.stdout:find("true") then
			command = { "lazygit" }
		elseif cwd == home or cwd:sub(1, #home + 1) == home .. "/" then
			-- home配下で実リポジトリがない=dotfiles(yadm)。yadmがGIT_WORK_TREE=homeを設定したサブシェルで開く
			command = { "yadm", "enter", "lazygit" }
		else
			command = { "lazygit" }
		end

		rex.session.new_layer({
			session_id = ctx.session_id,
			bounds = { x = 0.05, y = 0.05, w = 0.9, h = 0.9 },
			focus = true,
			layout = rex.layout.block({
				flavor = "com.superlogical.terminal.shell",
				options = {
					-- interactive: loginシェルが.zshrcを読まずlazygitがPATHに載らないため必須
					command = command,
					interactive = true,
					cwd = cwd,
				},
			}),
		})
		return true
	end,
})
