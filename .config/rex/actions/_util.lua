-- アクション間で共有する汎用処理
---@diagnostic disable: undefined-global, undefined-field

local M = {}

-- viewの全ブロックを順に走査し、fnがnil以外を返したらその値を返す
function M.each_block(view, fn)
	for _, w in ipairs(view.windows or {}) do
		for _, layer in ipairs(w.layers or {}) do
			for _, b in ipairs(layer.blocks or {}) do
				local result = fn(w, layer, b)
				if result ~= nil then
					return result
				end
			end
		end
	end
end

-- 表示中でlabelが一致するブロックを返す
function M.find_block(view, label)
	return M.each_block(view, function(w, layer, b)
		if b.label == label then
			return {
				block_id = b.block_id,
				focused = w.window_id == view.active_window_id and w.focused_block_id == b.block_id,
				layer_id = layer.layer_id,
				kind = layer.kind,
				state = layer.state,
			}
		end
	end)
end

-- フォーカス中ペインの実行中プログラムのcwd(取れなければHOME)
function M.cwd(ctx)
	local cwd = os.getenv("HOME") or ""
	local p = ctx.block_id and rex.block.call("com.superlogical.terminal", "process", { block_id = ctx.block_id })
	if p and p.foreground and p.foreground.cwd then
		cwd = p.foreground.cwd
	end
	return cwd
end

return M
