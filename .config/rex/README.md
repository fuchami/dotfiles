# Rex設定チートシート

document: https://www.superlogical.com/rex/docs/customize/config

## ファイル構成


| ファイル                | 役割                                                                                                                  |
|-------------------------|-----------------------------------------------------------------------------------------------------------------------|
| `init.lua`              | 入口。`keys`を読み込み、Amberをセットアップ（`plugins/`・`actions/`をimport）                                          |
| `keys.lua`              | 全`rex.bind`（ctrl+qプレフィックスほか）                                                                              |
| `plugins/*.lua`         | Amberで管理するプラグイン定義（smart-splits-backend-rex、rex-quickselect）                                            |
| `actions/*.lua`         | Amberが読み込むRexアクション（下記のgwq・lazygit）                                                                    |
| `actions/gwq.lua`       | `gwq_open`アクション（ワークスペース一覧からセッションを開く）                                                        |
| `actions/lazygit.lua`   | `lazygit_popup`アクション（フローティングペインでlazygitを開く）                                                      |
| `amber-lock.json`       | Amberのロックファイル。プラグインのcommitを固定（yadmでコミットする）                                                  |
| `.luarc.json`           | LuaLS用設定（Amberの型を参照）                                                                                        |

## プラグイン管理（Amber）

プラグインは [Amber](https://github.com/rawnly/amber)（Rexのプラグインマネージャー）で管理している。

- 本体は `~/.local/share/rex/amber`（`install.sh`で導入。新規マシンでは`yadm/bootstrap`が実行する）
- `plugins/*.lua` にプラグイン定義、`actions/*.lua` にアクション定義を置き、`init.lua` の `amber.setup` が読み込む
- `amber-lock.json` でcommitを固定する。`amber update`の後は忘れずにコミットする

```sh
amber           # プラグインウィンドウ（ctrl+q p）
amber install   # plugins/ に追加したプラグインを取得
amber update    # 更新
amber list      # 状態一覧
amber doctor    # 診断
```

設定を変えたら反映・確認は:

```sh
rex config check   # 構文チェック
rex config reload  # 読み込み直し
rex keymap         # 読み込み済みバインド一覧
```

優先順位: アプリ内「Change Shortcut…」＞ init.lua ＞ クライアントデフォルト。デフォルトを上書きするには`rex.bind`で同じキーに束ね直す。

---

## この設定のショートカット

### ctrl+q Prefix


| キー                         | 動作                                                                                 |
|------------------------------|--------------------------------------------------------------------------------------|
| `ctrl+q x`                   | ペインを閉じる                                                                       |
| `ctrl+q z`                   | ペインのzoom（最大化 / 復元）                                                        |
| `ctrl+q -`                   | 下に分割                                                                             |
| `ctrl+q shift+\`             | 右に分割（`ctrl+q \`でも同じ）                                                       |
| `ctrl+q [`                   | コピーモードに入る                                                                   |
| `ctrl+q h` `j` `k` `l`       | ペインのフォーカス移動（herdrのprefix+hjklと同じ）                                   |
| `ctrl+q shift+h` `j` `k` `l` | ペインを左 / 下 / 上 / 右へ移動                                                      |
| `ctrl+q r`                   | リサイズモードに入る（下記）                                                         |
| `ctrl+q s`                   | セッションをリネーム                                                                 |
| `ctrl+q space`               | **Quick Select**: 画面のURL・パス・ハッシュなどを選んでコピー(WezTerm相当のパターン) |
| `ctrl+q u`                   | **Quick Select**: URLを選んでブラウザで開く                                          |
| `ctrl+q o`                   | **gwq**: ワークスペース一覧から選んで開く                                            |
| `ctrl+q p`                   | **Amber**: プラグインウィンドウを開く                                                |


### リサイズモード（`ctrl+q r`で開始）


| キー                                    | 動作                          |
|-----------------------------------------|-------------------------------|
| `h` `j` `k` `l`                         | 左 / 下 / 上 / 右へ5%リサイズ |
| `shift+h` `shift+j` `shift+k` `shift+l` | 同じく10%                     |
| `enter` / `esc`                         | モードを抜ける                |

モード中はexclusive（他のキー入力は端末へ渡らない）。

### 直接キー（プレフィックスなし）


| キー        | 動作                                                                                                               |
|-------------|--------------------------------------------------------------------------------------------------------------------|
| `cmd+g`     | **lazygit**: フローティングペインで開く。cwdがgitリポジトリ外の`$HOME`配下なら`yadm enter lazygit`でdotfilesを開く |
| `ctrl+hjkl` | ペイン移動。Neovimがフォーカス中ならNeovimウィンドウへフォワード（smart-splits-backend-rex連携）                   |
| `ctrl+alt+hjkl` | ペインのリサイズ。Neovim内で端に達するとRexペインをリサイズ（Rex側のbindは不要。`ctrl+q r`のリサイズモードは任意のペイン用） |

---

## Rex for Macのデフォルトショートカット

※Rex 1.0系時点。アプリ側「Change Shortcut…」で変えられる（そちらが最優先）。

### アプリ・ウィンドウ

| キー | 動作 |
| --- | --- |
| `shift+cmd+p` | コマンドパレット（全アクションはここから呼べる） |
| `cmd+w` | Close（フォーカスされたペイン → タブ → ウィンドウの順） |
| `shift+cmd+n` / `shift+cmd+w` | 新規ウィンドウ / ウィンドウを閉じる |
| `ctrl+cmd+f` | フルスクリーン切替 |
| `cmd+,` / `shift+cmd+,` | 設定 / 診断 |
| `shift+cmd+.` | 通知を閉じる |

### セッション

| キー | 動作 |
| --- | --- |
| `cmd+n` / `alt+cmd+n` | 新規セッション / ホスト上に新規セッション |
| `cmd+k` | セッション切替（ピッカー） |
| `shift+cmd+t` | Undo Close（直近に閉じたペインを復活。連打で遡る） |
| `cmd+r` | セッション一覧の更新 |

### タブ

| キー | 動作 |
| --- | --- |
| `cmd+t` / `alt+cmd+w` | 新規タブ / タブを閉じる |
| `ctrl+tab`（`shift+cmd+]`）/ `ctrl+shift+tab`（`shift+cmd+[`） | 次 / 前のタブ |
| `cmd+1`〜`cmd+9` | タブNへ直接移動 |
| `ctrl+shift+↑/↓` | タブの並べ替え |
| `alt+cmd+u` | 未読マーク |

### ペイン

| キー | 動作 |
| --- | --- |
| `cmd+d` / `shift+cmd+d` | 右 / 下に分割 |
| `shift+cmd+←↑→↓` | 左 / 上 / 右 / 下に分割 |
| `cmd+enter` | 自動で最適な方向に分割 |
| `alt+cmd+←↑→↓` | フォーカス移動 |
| `cmd+]` / `cmd+[` | 次 / 前のペイン |
| `alt+shift+cmd+←↑→↓` | ペインの入れ替え |
| `shift+cmd+enter` | ズーム（最大化 / 復元） |
| `alt+cmd+enter` / `alt+cmd+m` | フローティング化 / フロート最小化 |
| `cmd+p` | Go To Anything（`pane.go_to`。現stable版では未対応） |
| `shift+cmd+g` | ディレクトリを指定して新規タブ |
| `ctrl+cmd+i` | カーソル位置にパスを挿入 |
| `cmd+y` | Quick Look（ホバー中のリンク・ファイルをプレビュー） |

### コピーモード（`shift+cmd+c`で開始 / `esc`で退出。vi風）

| キー | 動作 |
| --- | --- |
| `h` / 数字 | 移動 / カウント |
| `v` | 選択開始（ビジュアル） |
| `o` | 選択端の入れ替え |
| `y` | ヤンク（コピー） |
| `shift+d` | 行末までヤンク |
| `/` / `n` | 検索 / 次の一致 |
| `f` / `;` | 文字検索 / 繰り返し |

### スクロール・検索・フォント

| キー | 動作 |
| --- | --- |
| `cmd+↑/↓` | プロンプト間ジャンプ |
| `cmd+pageup/pagedown` / `cmd+home/end` | ページ / 先頭・末尾 |
| `cmd+f` / `cmd+g` / `shift+cmd+g` | 検索 / 次 / 前 |
| `shift+cmd+=` / `cmd+-` / `cmd+0` | フォント拡大 / 縮小 / リセット |

### 見た目

| キー | 動作 |
| --- | --- |
| `cmd+/` / `cmd+.` | サイドバー / アクティビティ表示切替 |
| `shift+cmd+s` / `alt+cmd+t` | タブスタイル切替 / ツールバー一時表示 |
| `alt+cmd+f` | サイドバーのフィルタにフォーカス |

