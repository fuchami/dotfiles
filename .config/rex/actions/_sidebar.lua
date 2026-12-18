-- 右サイドバーを開く・フォーカス・非表示にする共通処理
---@diagnostic disable: undefined-global, undefined-field

local SIDEBAR_PREFIX = "rex-sidebar:"
local M = {
	RATIO = 0.5, -- 左(今のペイン)が50%、サイドバーは50%
	LEAF_LABEL_PREFIX = SIDEBAR_PREFIX .. "leaf-",
}
-- 浮動レイヤーとして表示するときの位置(右側)
local SIDEBAR_BOUNDS = { M.RATIO, 0, 1 - M.RATIO, 1 }

-- 排他表示するサイドバーのラベルかどうか
local function is_sidebar(label)
	return type(label) == "string" and label:sub(1, #SIDEBAR_PREFIX) == SIDEBAR_PREFIX
end

-- ブロックを右下カプセルへ最小化する。タイル表示なら浮動レイヤーへ移してから畳む。
-- 最後の可視ペインなどで最小化できない場合はdetachにフォールバックする。
local function minimize(ctx, block_id, layer_id, layer_kind, state)
	if state == "minimized" then
		return
	end
	if layer_kind == "tiled" then
		local floated, err = rex.session.float_block({
			session_id = ctx.session_id,
			block_id = block_id,
			bounds = SIDEBAR_BOUNDS,
		})
		if not floated then
			return nil, err
		end
		layer_id = floated.layer_id
	end
	local minimized = rex.session.set_layer_state({
		session_id = ctx.session_id,
		layer_id = layer_id,
		state = "minimized",
	})
	if not minimized then
		return rex.session.detach_block({ session_id = ctx.session_id, block_id = block_id })
	end
	return minimized
end

-- viewの全ブロックを順に走査し、fnがnil以外を返したらその値を返す
local function each_block(view, fn)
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

-- 表示中の他のサイドバーを隠す
local function hide_others(ctx, keep_id)
	local view = rex.session.view({ session_id = ctx.session_id }) or {}
	each_block(view, function(_, layer, b)
		if b.block_id ~= keep_id and is_sidebar(b.label) then
			minimize(ctx, b.block_id, layer.layer_id, layer.kind, layer.state)
		end
	end)
end

-- サイドバーを探す。
-- 見つかればblock_id、フォーカス中か、detachedかを返す。表示中ならlayer_id、layerのkind、stateも返す。
function M.find(session_id, label)
	local view = rex.session.view({ session_id = session_id }) or {}
	local found = each_block(view, function(w, layer, b)
		if b.label == label then
			return {
				block_id = b.block_id,
				focused = w.window_id == view.active_window_id and w.focused_block_id == b.block_id,
				layer_id = layer.layer_id,
				layer_kind = layer.kind,
				state = layer.state,
			}
		end
	end)
	if found then
		return found.block_id, found.focused, false, found.layer_id, found.layer_kind, found.state
	end
	local all = rex.session.list_blocks({ session_id = session_id }) or {}
	for _, b in ipairs(all.blocks or {}) do
		if b.label == label and b.placement ~= "placed" then
			return b.block_id, false, true
		end
	end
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

-- サイドバーを分割する基準ブロック。フォーカスがフローティングや別タブのペインにあれば、アクティブウィンドウのタイル層から選ぶ。
local function anchor_block(ctx)
	local view = rex.session.view({ session_id = ctx.session_id }) or {}
	local fallback
	local picked = each_block(view, function(w, layer, b)
		if w.window_id == view.active_window_id and layer.kind == "tiled" and not is_sidebar(b.label) then
			if b.block_id == ctx.block_id then
				return b.block_id
			end
			fallback = fallback or b.block_id
		end
	end)
	return picked or fallback or ctx.block_id
end

-- opts = { label = サイドバーのラベル, command = サイドバーで実行するコマンド配列, cwd = 作業ディレクトリ }
function M.toggle(ctx, opts)
	local id, focused, detached, layer_id, layer_kind, state = M.find(ctx.session_id, opts.label)
	if id then
		if focused then
			-- 表示中でフォーカス中: 右下カプセルへ最小化する(プロセスは生き続ける)
			return minimize(ctx, id, layer_id, layer_kind, state)
		elseif not detached and state ~= "minimized" then
			-- 表示中(別タブまたは非フォーカス): 移る
			if layer_kind == "floating" then
				local raised, err = rex.session.raise_layer({ session_id = ctx.session_id, layer_id = layer_id })
				if not raised then
					return nil, err
				end
			end
			local moved = rex.session.focus_block({ block_id = id })
			hide_others(ctx, id)
			return moved
		end

		-- detachedまたは最小化: 右に戻してフォーカス
		local placed, err = rex.session.move_block({
			session_id = ctx.session_id,
			block_id = id,
			anchor_block_id = anchor_block(ctx),
			direction = "horizontal",
			side = "after",
			ratio = M.RATIO,
		})

		if not placed then
			return nil, err
		end

		rex.session.focus_block({ block_id = id })
		hide_others(ctx, id)
		return placed
	end

	-- 無ければ右に分割して開く
	local created, err = rex.session.new_split({
		session_id = ctx.session_id,
		anchor_id = anchor_block(ctx),
		direction = "horizontal",
		side = "after",
		ratio = M.RATIO,
		focus = true,
		layout = rex.layout.block({
			flavor = "com.superlogical.terminal.shell",
			label = opts.label,
			options = { command = opts.command, cwd = opts.cwd },
		}),
	})
	if created then
		hide_others(ctx, created.block_ids and created.block_ids[1])
	end
	return created, err
end

return M
