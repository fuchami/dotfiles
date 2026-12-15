---@type AmberPluginSpec
return {
	"babarot/rex-workspaces",
	main = "rex-workspaces",
	-- CLI は Lua プラグインと別パーツ。同じ checkout からビルドして版を揃える
	build = '"$HOME/.local/share/mise/shims/go" build -ldflags "$(scripts/ldflags.sh)" -o "$AMBER_BIN_DIR/rex-workspaces" .',
	opts = {
		-- Rex のアクション内 PATH には .amber/bin が無いので絶対パスで渡す
		bin = os.getenv("HOME") .. "/.local/share/rex/plugins/.amber/bin/rex-workspaces",
		-- ghq も mise shim の絶対パスなら server の最小 PATH でも解決できる
		repos = { os.getenv("HOME") .. "/.local/share/mise/shims/ghq", "list", "--full-path" },
		layout = function(wt)
			local workspaces = require("rex-workspaces")
			return rex.layout.horizontal(0.6, workspaces.pane(wt, "opencode"), workspaces.pane(wt))
		end,
	},
}
