-- nvim_sidebar: 右サイドバーの Neovim を開く・フォーカス・非表示
---@diagnostic disable: undefined-global, undefined-field

local LABEL = "nvim-sidebar"
local RATIO = 0.7 -- 左（今のペイン）が 70%、サイドバーは 30%

-- サイドバーを探す。
-- 表示中なら block_id とフォーカス中の block_id、
-- 非表示（detached）なら block_id だけを返す。
local function find_sidebar(session_id)
	local view = rex.session.view({ session_id = session_id })
	for _, w in ipairs(view.windows or {}) do
		for _, layer in ipairs(w.layers or {}) do
			for _, b in ipairs(layer.blocks or {}) do
				if b.label == LABEL then
					return b.block_id, w.focused_block_id
				end
			end
		end
	end
	local all = rex.session.list_blocks({ session_id = session_id })
	for _, b in ipairs(all.blocks or {}) do
		if b.label == LABEL and b.placement ~= "placed" then
			return b.block_id
		end
	end
end

return {
	category = "Tools",
	actions = {
		{
			name = "nvim_sidebar",
			title = "Neovim: 右サイドバーをトグル",
			run = function(ctx)
				local id, focused = find_sidebar(ctx.session_id)
				if id then
					if focused and focused == id then
						-- 表示中でフォーカス中: 非表示にする（プロセスは生き続ける）
						return rex.session.detach_block({ session_id = ctx.session_id, block_id = id })
					elseif focused then
						-- 表示中だが非フォーカス: 移る
						return rex.session.focus_block({ block_id = id })
					end
					-- 非表示だった: 右に戻してフォーカス
					local placed = rex.session.move_block({
						session_id = ctx.session_id,
						block_id = id,
						anchor_block_id = ctx.block_id,
						direction = "horizontal",
						side = "after",
						ratio = RATIO,
					})
					rex.session.focus_block({ block_id = id })
					return placed
				end

				-- 無ければ右に分割して開く
				local terminal = "com.superlogical.terminal"
				local cwd = os.getenv("HOME") or ""
				local p = ctx.block_id and rex.block.call(terminal, "process", { block_id = ctx.block_id })
				if p and p.foreground and p.foreground.cwd then
					cwd = p.foreground.cwd
				end

				return rex.session.new_split({
					session_id = ctx.session_id,
					anchor_id = ctx.block_id,
					direction = "horizontal",
					side = "after",
					ratio = RATIO,
					focus = true,
					layout = rex.layout.block({
						flavor = terminal .. ".shell",
						label = LABEL,
						options = { command = { "nvim" }, cwd = cwd },
					}),
				})
			end,
		},
	},
}
