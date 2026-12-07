-- quick select: フォーカス中ペインの画面テキストから候補を抽出し、ピッカーで選んでコピー/ブラウザで開く
---@diagnostic disable: undefined-global

local quick_select = require("actions.quick_select.extract")
local extract = quick_select.extract

local function read_screen()
	local r, ferr = rex.block.call("com.superlogical.terminal", "format", { format = "text" })
	if not (r and r.content) then
		error("画面テキストを取得できませんでした: " .. tostring(ferr), 0)
	end
	-- formatはスクロールバック全体を返すが、ビューポートだけを取るAPIはない。
	-- 見えている画面はバッファ末尾のrows行なので、1行の最大バイト数(UTF-8最大4バイト/セル)から末尾を切り出し、
	-- 末尾rows行だけを対象にする(切り出し境界の部分行は捨てる)
	-- shortcut: ZWJ連続絵文字のように4バイト/セルを超える行があると、その分だけ画面上端が欠ける
	-- shortcut: formatは末尾の空白画面行を返さないため、画面下部に空白があるとその分だけ画面外の行が混入する。直すにはビューポート範囲限定のformat/capture APIが必要
	local size = rex.block.call("com.superlogical.terminal", "size", {})
	local rows = size and size.rows or 96
	local cols = size and size.columns or 80
	return quick_select.last_lines(r.content:sub(-(rows * (cols * 4 + 1))), rows)
end

rex.action({
	name = "quick_select",
	title = "Quick Select: 画面のテキストをコピー",
	category = "Pane",
	run = function()
		local items = extract(read_screen())

		if #items == 0 then
			error("Quick Select: 候補が見つかりませんでした", 0)
		end

		local sel, why = rex.ui.pick({ title = "quick select>", placeholder = "Filter", items = items })

		if not sel then
			if why == "cancelled" then
				return true
			end
			error("Quick Select: ピッカーを表示できませんでした: " .. tostring(why), 0)
		end

		local cp = rex.exec({ "pbcopy" }, { stdin = sel })
		if not (cp and cp.ok) then
			error("コピーに失敗しました: " .. tostring(cp and cp.stderr), 0)
		end

		return true
	end,
})

rex.action({
	name = "quick_select_open",
	title = "Quick Select: 選んだURLを開く",
	category = "Pane",
	run = function()
		local all = extract(read_screen())

		-- `open`で開ける(http/https/file)スキームだけに絞る。git@やmarkdownの相対パスはコピー版で取れる
		local urls = {}
		for _, it in ipairs(all) do
			if it.detail == "URL" and (it.title:find("^https?://") or it.title:find("^file://")) then
				urls[#urls + 1] = it
			end
		end

		if #urls == 0 then
			if #all == 0 then
				error("Quick Select: URLが見つかりませんでした", 0)
			end

			local kinds = {}
			for i, it in ipairs(all) do
				if i > 10 then
					kinds[#kinds + 1] = ("…ほか%d件"):format(#all - 10)
					break
				end
				kinds[#kinds + 1] = it.detail
			end
			error(
				"Quick Select: URLが見つかりませんでした(他の候補: " .. table.concat(kinds, ", ") .. ")",
				0
			)
		end

		local sel, why = rex.ui.pick({ title = "open url>", placeholder = "Filter", items = urls })

		if not sel then
			if why == "cancelled" then
				return true
			end
			error("Quick Select: ピッカーを表示できませんでした: " .. tostring(why), 0)
		end

		local op = rex.exec({ "open", sel })
		if not (op and op.ok) then
			error("開けませんでした: " .. tostring(op and op.stderr), 0)
		end

		return true
	end,
})
