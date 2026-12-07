-- quick_select の抽出ロジック(extract.lua)をfixtureで検証する
-- 実行: lua ~/.config/rex/actions/quick_select/extract_test.lua(extract.luaは純粋なのでstub不要)

local here = (arg and arg[0] and arg[0]:match("^(.*)/")) or "."
local qs = dofile(here .. "/extract.lua")

local screen = table.concat({
	"┃  docs: [README](https://example.com/docs?a=1)",
	"┃  clone git@github.com:org/repo.git and /Users/fuchami/code/app",
	"--- a/src/foo.rs",
	"+++ b/src/foo.rs",
	"┃  image sha256:" .. string.rep("ab", 32),
	"┃  bg #deadbe id 123e4567-e89b-12d3-a456-426614174000",
	"┃  ipfs Qm" .. string.rep("ab", 22),
	"┃  commit a1b2c3d4e5f67 host 10.0.0.5 port :8080 addr 0xdeadbeef pid 12345 time 14:52",
}, "\n")

local by_kind = {}
for _, it in ipairs(qs.extract(screen)) do
	by_kind[it.detail] = by_kind[it.detail] or {}
	table.insert(by_kind[it.detail], it.title)
	if os.getenv("QS_DEBUG") then
		print(it.detail, it.title)
	end
end

local function find(kind, value)
	for _, v in ipairs(by_kind[kind] or {}) do
		if v == value then
			return true
		end
	end
	return false
end

assert(find("URL", "https://example.com/docs?a=1"), "markdown URL")
assert(find("URL", "git@github.com:org/repo.git"), "git@ URL")
assert(find("path", "/Users/fuchami/code/app"), "絶対パスの先頭/")
assert(find("diff", "src/foo.rs"), "diff capture")
assert(not find("path", "a/src/foo.rs"), "diffはpathに二重化しない")
assert(find("sha256", string.rep("ab", 32)), "docker sha256")
assert(find("color", "#deadbe"), "color")
assert(find("uuid", "123e4567-e89b-12d3-a456-426614174000"), "uuid")
assert(find("ipfs", "Qm" .. string.rep("ab", 22)), "ipfs")
assert(find("sha", "a1b2c3d4e5f67"), "git sha")
assert(not find("sha", "deadbeef"), "0x内のhexはshaのまま残らない")
assert(find("ip", "10.0.0.5"), "ipv4")
assert(not find("ipv6", ":8080"), "ポートはipv6に誤認しない")
assert(not find("ipv6", "14:52"), "時刻はipv6に誤認しない")
assert(find("address", "0xdeadbeef"), "0x address")
assert(find("number", "12345"), "number")

-- URLフィルタ(openアクション用)
local urls = {}
for _, it in ipairs(qs.extract(screen)) do
	if it.detail == "URL" then
		urls[#urls + 1] = it.title
	end
end
assert(#urls == 2, "URLは2件: " .. #urls)

-- レビュー指摘分: URLの括弧・日本語、日本語パス、::1
local screen2 = table.concat({
	"see (https://example.com/a)",
	"詳細はhttps://example.com/release-v2を参照してください",
	"listening on [::1] and fe80::1",
	"log /Users/fuchami/設定/app/logs done",
}, "\n")

local items2, urls2 = {}, {}
for _, it in ipairs(qs.extract(screen2)) do
	items2[#items2 + 1] = it
	if it.detail == "URL" then
		urls2[#urls2 + 1] = it.title
	end
end

local function has(list, value)
	for _, v in ipairs(list) do
		if v == value then
			return true
		end
	end
	return false
end

assert(has(urls2, "https://example.com/a"), "括弧の前で止まる")
assert(not has(urls2, "https://example.com/a)"), "URLに)を含まない")
assert(has(urls2, "https://example.com/release-v2"), "URLは高バイトの前で止まる")
assert(#urls2 == 2, "URLは2件: " .. #urls2)
for _, it in ipairs(items2) do
	if it.detail == "ipv6" then
		assert(it.title == "::1" or it.title == "fe80::1", "ipv6誤認: " .. it.title)
	end
	if it.detail == "path" then
		assert(it.title == "/Users/fuchami/設定/app/logs", "path誤認: " .. it.title)
	end
end
assert(
	has(
		(function()
			local p = {}
			for _, it in ipairs(items2) do
				if it.detail == "ipv6" then
					p[#p + 1] = it.title
				end
			end
			return p
		end)(),
		"::1"
	),
	"::1"
)
assert(
	has(
		(function()
			local p = {}
			for _, it in ipairs(items2) do
				if it.detail == "path" then
					p[#p + 1] = it.title
				end
			end
			return p
		end)(),
		"/Users/fuchami/設定/app/logs"
	),
	"日本語パスは1件にまとまる"
)

-- レビュー指摘分3: URL内部の括弧・IPv6リテラル・markdownの平衡括弧
local screen3 = table.concat({
	"wiki https://en.wikipedia.org/wiki/Foo_(bar) end",
	"open http://[::1]:3000 now",
	"docs [README](https://example.com/wiki/Foo_(bar)) done",
	"clone git@github.com:org/repo.git",
	"br [see https://example.com/a] end",
}, "\n")
local urls3 = {}
for _, it in ipairs(qs.extract(screen3)) do
	if it.detail == "URL" then
		urls3[#urls3 + 1] = it.title
	end
end
assert(has(urls3, "https://en.wikipedia.org/wiki/Foo_(bar)"), "URL内の括弧は保持")
assert(has(urls3, "http://[::1]:3000"), "URL内の]は保持")
assert(has(urls3, "https://example.com/wiki/Foo_(bar)"), "markdown内の括弧URL")
assert(has(urls3, "git@github.com:org/repo.git"), "git@もURL候補")
assert(has(urls3, "https://example.com/a"), "末尾の不釣り合いな]は削る")
assert(not has(urls3, "https://example.com/a]"), "URLに]を含まない")

-- レビュー指摘分5: 40文字を超えるhexランは先頭40文字をsha候補にする
local sha_line = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  empty.txt"
local sha_items = {}
for _, it in ipairs(qs.extract(sha_line)) do
	if it.detail == "sha" then
		sha_items[#sha_items + 1] = it.title
	end
end
assert(has(sha_items, "e3b0c44298fc1c149afbf4c8996fb92427ae41e4"), "64桁hexは先頭40文字をsha候補に")

-- レビュー指摘分4: 候補数の上限(100件で打ち切り)
local flood = {}
for i = 1000, 1100 do
	flood[i - 999] = i
end
local flooded = #qs.extract(table.concat(flood, " "))
assert(flooded == 100, "候補は100件に打ち切り: " .. flooded)

-- ビューポート行選択(last_lines): 空行も1行として数え、画面外の行を混入させない
local viewport = "above\nhttps://example.com/off-screen\nfill1\nfill2\n\n\n"
assert(qs.last_lines(viewport, 4) == "fill1\nfill2\n\n", "空行を含む末尾4行(画面外は除外)")
assert(qs.last_lines("a\n\nb", 3) == "a\n\nb", "末尾に改行がなくても全行取れる")
assert(qs.last_lines("a\nb", 5) == "a\nb", "行数が少ないときは全部")

print("OK")
