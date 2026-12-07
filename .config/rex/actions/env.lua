---@diagnostic disable: undefined-global

-- サーバープロセス用のexec環境。アクション共通
-- アクション内のrex.execはloginシェルを通らない(.zprofileのmise shimsも届かない)ので、
-- clear_envで素の環境を作り、必要最小限のenvを渡してmiseのshims経由で呼ぶ。
-- miseの置き場所を変えたらここも変える
local home = os.getenv("HOME") or ""
return {
	clear_env = true,
	env = {
		HOME = home,
		XDG_CONFIG_HOME = home .. "/.config",
		PATH = home .. "/.local/share/mise/shims:/usr/bin:/bin:/usr/sbin:/sbin",
	},
}
