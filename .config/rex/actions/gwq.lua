-- gwq: ワークスペース(セッション)を開く
---@diagnostic disable: undefined-global

-- アクション内のrex.execはサーバープロセス環境(PATH=/usr/bin:/bin等)で動くため、
-- loginシェルのPATHは届かない。mise管理のツールはshimsの絶対パスで呼ぶ
local gwq = (os.getenv("HOME") or "") .. "/.local/share/mise/shims/gwq"

---@type RexAction[]
local actions = {
	{
		name = "gwq_open",
		title = "gwq: ワークスペースを開く",
		run = function(ctx)
			local r, werr = rex.exec({ gwq, "list", "-g", "--json" })
			if not (r and r.ok) then
				error("gwq listを実行できませんでした: " .. tostring(werr or (r and r.stderr)), 0)
			end

			local parsed = rex.json.decode(r.stdout)
			if not parsed then
				error("gwqの出力をJSONとして解釈できませんでした", 0)
			end

			-- rex.ui.pickは選ばれたitemのid(path)を文字列で返す
			local function label_of(p)
				-- shortcut: ラベルは末尾2セグメント(owner/repo)。別ownerの同名リポジトリでも区別できる。ghq標準以外のレイアウトなら見直す
				return p:match("[^/]+/[^/]+$") or p
			end
			local items = {}
			for _, ws in ipairs(parsed) do
				if ws.path then
					table.insert(items, { id = ws.path, title = label_of(ws.path), subtitle = ws.path })
				end
			end
			if #items == 0 then
				return true
			end

			local sel = rex.ui.pick({ title = "gwq>", items = items })
			if not sel then
				return true
			end
			local label = label_of(sel)

			-- 同名ラベルのセッションが既にあればそれへ飛ぶ
			local listed = rex.call("session.list")
			for _, s in ipairs((listed and listed.sessions) or {}) do
				if s.label == label then
					if ctx and ctx.client_id then
						rex.client.queue("session.select", { session_id = s.session_id })
					end
					return true
				end
			end

			local created, cerr = rex.call("session.create", {
				label = label,
				initial_windows = {
					{
						layout = rex.layout.block({
							flavor = "com.superlogical.terminal.shell",
							options = { cwd = sel },
						}),
					},
				},
			})
			if not created then
				error("セッション作成に失敗: " .. tostring(cerr), 0)
			end
			if ctx and ctx.client_id then
				rex.client.queue("session.select", { session_id = created.session_id })
			end
			return true
		end,
	},
}

return { category = "Workspaces", actions = actions }
