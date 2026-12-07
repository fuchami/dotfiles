-- 画面テキストからWezTermのQuick Select相当のパターンで候補を抽出する純粋なロジック
-- パターンはWezTermのQuick Selectデフォルト(wezterm-gui/src/overlay/quickselect.rsのPATTERNS)に合わせている

local icons = {
	URL = "link",
	path = "document",
	diff = "document",
	sha256 = "code",
	sha = "code",
	uuid = "code",
	ipfs = "code",
	color = "code",
	address = "code",
	ip = "server",
	ipv6 = "server",
	number = "tag",
}

-- regexの{N}や|がないので、繰り返しはstring.rep、選択はパターンごとの列挙で置き換えている
local uuid = string.rep("[0-9a-f]", 8)
	.. "%-"
	.. string.rep("[0-9a-f]", 4)
	.. "%-"
	.. string.rep("[0-9a-f]", 4)
	.. "%-"
	.. string.rep("[0-9a-f]", 4)
	.. "%-"
	.. string.rep("[0-9a-f]", 12)

-- テキストから末尾n行を取り出す(空行も1行として数える。行単位なのでマルチバイトの切れ目問題も起きない)
local function last_lines(text, n)
	text = text:gsub("\n$", "") -- 末尾の改行1個は行の終端であって空行ではない
	local lines = {}
	for line in (text .. "\n"):gmatch("([^\n]*)\n") do
		lines[#lines + 1] = line
	end
	local out = {}
	for i = math.max(1, #lines - n + 1), #lines do
		out[#out + 1] = lines[i]
	end
	return table.concat(out, "\n")
end

local function extract(screen)
	local seen, items = {}, {}
	local function add(text, detail)
		if #text < 2 or seen[text] then
			return
		end
		seen[text] = true
		-- 既存候補に含まれるものは捨てる。既存を置き換えるのは0x表記(address)のときだけ
		-- ("fe80::1"と"::1"のような、包含関係でも別物の候補を守るため)
		for i = #items, 1, -1 do
			local t = items[i].title
			if t:find(text, 1, true) then
				return
			end
			if detail == "address" and text:find(t, 1, true) then
				seen[t] = nil
				table.remove(items, i)
			end
		end
		table.insert(items, { id = text, title = text, icon = icons[detail], detail = detail })
	end

	-- 優先度の高いパターンが取った範囲はrestから除いていく。mapがnilを返すとそのマッチはrestに残る。
	-- keep=trueのときはマッチをrestに残したまま候補だけ登録する
	local rest = screen
	local function collect(pattern, map, detail, keep)
		local found = {}
		rest = rest:gsub(pattern, function(...)
			local value = ...
			if map then
				value = map(...)
			end
			if value then
				found[#found + 1] = value
				if keep then
					return nil
				end
				return " "
			end
			return nil
		end)
		for _, v in ipairs(found) do
			add(v, detail)
		end
	end

	collect("%[[^%]]*%](%b())", function(md)
		return md:sub(2, -2)
	end, "URL") -- markdown_url(括弧の釣り合いまで見るので、URL自体に括弧が含まれていても切れない)
	-- 停止文字に ASCII 空白・マルチバイト(高バイト)を入れる。
	-- 文末の`(url)`対策は`)`/`]`をストップ文字にする代わりに、mapで「対応する開き括弧のない末尾の閉じ括弧」だけ削る
	for _, prefix in ipairs({ "https?://", "git@", "git://", "ssh://", "ftp://", "file://" }) do
		collect(prefix .. "[^%s\128-\255]+", function(u)
			while true do
				local last = u:sub(-1)
				local drop = false
				if last == ")" then
					local _, open = u:gsub("%(", "")
					local _, close = u:gsub("%)", "")
					drop = close > open
				elseif last == "]" then
					local _, open = u:gsub("%[", "")
					local _, close = u:gsub("%]", "")
					drop = close > open
				end
				if not drop then
					break
				end
				u = u:sub(1, -2)
			end
			return (u:gsub("[%.,;:!?]+$", ""))
		end, "URL")
	end

	-- diff
	collect("%-%-%- a/(%S+)", nil, "diff") -- diff_a
	collect("%+%+%+ b/(%S+)", nil, "diff") -- diff_b

	collect("sha256:([0-9a-f]+)", function(h)
		if #h == 64 then
			return h
		end
	end, "sha256") -- docker

	-- 高バイトをクラスに含めて日本語ディレクトリも1件の候補になるようにする
	collect("[%w._@%/~%-\128-\255]+", function(p)
		if p:find("/") then
			return (p:gsub("/+$", ""))
		end
	end, "path")

	-- 固定長の識別子
	collect("#%x%x%x%x%x%x", nil, "color")
	collect(uuid, nil, "uuid")
	collect("Qm" .. string.rep("[%a%d]", 44), nil, "ipfs")

	-- shaだけはrestから除かない。0xdeadbeefのような表記で後続のaddressが全体を取れるようにするため。
	-- その代わり、40文字超のランは40文字目以降が候補の外側に残るため、その中の数字からnumber候補が漏れて出ることがある(許容)
	collect("[0-9a-f]+", function(w)
		-- 40文字を超えるラン(sha256sumやSHA-256形式のgit log)は先頭40文字を取る(WezTermの{7,40}と同じく左端からのマッチ)
		if #w >= 7 then
			return w:sub(1, 40)
		end
	end, "sha", true)

	-- ネットワークと数値
	collect("%d+%.%d+%.%d+%.%d+", nil, "ip")
	collect("[%x:]+", function(t)
		local _, colons = t:gsub(":", "")
		if colons >= 2 and #t >= 3 then
			return t
		end -- "::1" を許す("::"だけは弾く)
		if colons == 1 and #t >= 4 and t:find("%a") then
			return t
		end
	end, "ipv6")
	collect("0x%x+", nil, "address")
	collect("%d+", function(w)
		if #w >= 4 then
			return w
		end
	end, "number")

	-- 候補が多すぎるとピッカーが重くなる。優先度順に追加しているので末尾(低優先度)を切り捨てる
	for i = 101, #items do
		items[i] = nil
	end

	return items
end

return { extract = extract, last_lines = last_lines }
