# Rex cheat sheet

document: https://www.superlogical.com/rex/docs/customize/config

## Plugin Manager

プラグインは[Amber](https://github.com/rawnly/amber)で管理。

```sh
amber           # プラグインウィンドウ(ctrl+q p)
amber install   # plugins/ に追加したプラグインを取得
amber update    # 更新
amber list      # 状態一覧
amber doctor    # 診断
```

`rex-fzf-links`はホスト側にfzf(0.46以上)が必要。
`rex-workspaces`はAmberのビルドでCLIを`~/.local/share/rex/plugins/.amber/bin`に入れる(Goが必要)。

設定を変えたら反映・確認は:

```sh
rex config check   # 構文チェック
rex config reload  # 読み込み直し
rex keymap         # 読み込み済みバインド一覧
```

---

## Custom Keybinds

### ctrl+q Leader


| キー                         | 動作                                                                                 |
|------------------------------|--------------------------------------------------------------------------------------|
| `ctrl+q x`                   | ペインを閉じる                                                                       |
| `ctrl+q z`                   | ペインのzoom(最大化 / 復元)                                                        |
| `ctrl+q -`                   | 下に分割                                                                             |
| `ctrl+q shift+\`             | 右に分割(`ctrl+q \`でも同じ)                                                       |
| `ctrl+q [`                   | コピーモードに入る                                                                   |
| `ctrl+q h` `j` `k` `l`       | ペインのフォーカス移動                                                               |
| `ctrl+q shift+h` `j` `k` `l` | ペインを左 / 下 / 上 / 右へ移動                                                      |
| `ctrl+q r`                   | リサイズモードに入る(下記)                                                         |
| `ctrl+q s`                   | セッションをリネーム                                                                 |
| `ctrl+q space`               | **fzf-links**: ペイン内のリンクをfzfで選んで開く(ctrl-yでコピー)                  |
| `ctrl+q u`                   | **fzf-links**: 最新のリンクを開く                                                    |
| `ctrl+q o`                   | **workspaces**: リポジトリを選び、そのセッション/worktreeを開く                     |
| `ctrl+q w`                   | **workspaces**: フォーカス中のリポジトリに新しいworktreeタブを作る                  |
| `ctrl+q shift+w`             | **workspaces**: worktreeのタブを閉じ、作業が済んでいればworktreeも削除             |
| `ctrl+q p`                   | **Amber**: プラグインウィンドウを開く                                                |


### リサイズモード(`ctrl+q r`で開始)


| キー                                    | 動作                          |
|-----------------------------------------|-------------------------------|
| `h` `j` `k` `l`                         | 左 / 下 / 上 / 右へ5%リサイズ |
| `shift+h` `shift+j` `shift+k` `shift+l` | 同じく10%                     |
| `enter` / `esc`                         | モードを抜ける                |

モード中はexclusive(他のキー入力は端末へ渡らない)。

### 直接キー(リーダーなし)


| キー        | 動作                                                                                                               |
|-------------|--------------------------------------------------------------------------------------------------------------------|
| `cmd+g`     | **lazygit**: フローティングペインで開く。既に開いていれば何もしない。cwdがgitリポジトリ外の`$HOME`配下なら`yadm enter lazygit`でdotfilesを開く |
| `cmd+e` | **Neovim**: 右サイドバーをトグル |
| `cmd+i` | **leaf**: 右サイドバーをトグル。`leaf open`(最近の文書ピッカー)を開く |
| `cmd+o` | **leaf**: 右サイドバーに`leaf pr`(PR・Issue一覧)を表示 |
| `cmd+b` | **leaf**: 右サイドバーに`leaf browser`(ブラウザ)を表示 |
| `ctrl+hjkl` | ペイン移動。Neovimがフォーカス中ならNeovimウィンドウへフォワード(smart-splits-backend-rex連携)                   |
| `ctrl+alt+hjkl` | ペインのリサイズ。Neovim内で端に達するとRexペインをリサイズ(Rex側のbindは不要。`ctrl+q r`のリサイズモードは任意のペイン用) |

nvimとleafのサイドバーはウィンドウごとに独立してフォーカス中のペインの右50%にタイル表示で開き、排他表示は同じウィンドウ内だけで、同時に表示されるのはそのウィンドウ内でいずれか1つだけ。

サイドバーをもう一度トグルすると、右下のカプセルへ最小化され、プロセスは動き続ける。キーで復帰させるとフォーカス中のペインの右50%のタイル表示に戻る。カプセルをクリックした場合は右50%の浮動パネルとして復帰し、他のサイドバーは隠さない。タブ内でサイドバーだけがペインの場合はカプセルにならず、detachされてタブも閉じる。カプセルのコーナーはRexアプリの設定「Minimized floating windows」(Interface > Panes)で変更できる。

---

