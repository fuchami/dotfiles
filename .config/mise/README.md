# mise

[mise](https://mise.jdx.dev/)のグローバル設定。開発ツール・brewパッケージ・macOS defaultsを宣言的に管理する。

## ファイル構成

| ファイル | 役割 |
|---|---|
| `config.toml` | エントリポイント + `[tools]`(開発ツールのバージョン) |
| `conf.d/packages.toml` | brewパッケージ(macOS専用・mise registry非対応分) |
| `conf.d/macos.toml` | Dock / Finder / トラックパッドなどのdefaults |

## 開発ツール(`[tools]`)

`config.toml`の`[tools]`を編集して管理する。

```sh
mise install --dry-run  # 入る予定の確認
mise upgrade            # 全ツールを更新
```

`latest`指定でも`mise.lock`に解決済みバージョンが記録されるので、再現性は確保される。

## brew package

追加・削除は`conf.d/packages.toml`を編集してから適用する。

```sh
# 削除(宣言から外したら、未宣言パッケージを掃除)
# ※ まず--dry-runで確認すること
mise bootstrap packages prune --manager brew --dry-run
mise bootstrap packages prune --manager brew-cask --dry-run

# 適用
mise bootstrap --only packages --dry-run
mise bootstrap --only packages

# アップデート
mise bootstrap packages upgrade               # 一括更新(auto_updates系のアプリは自己更新のためスキップ)
mise bootstrap packages upgrade brew:wget     # 個別更新

# 一覧・状態確認
mise bootstrap packages status
```

### brew / brew-caskの扱い

- formulaは`brew:xxx`、caskは`brew-cask:xxx`として`packages.toml`で管理する(すべてmise管理。`adopt = true`は付けない)。
- パッケージの追加・更新・削除はmise側で行う。日常運用で`brew upgrade` / `brew upgrade --cask`は使わない(mise管理を迂回してズレるため)。`brew update`は不要。
- 状態確認の`brew leaves` / `brew list`は読み取り専用なので使ってよい。Homebrewのprefixにmiseが入れているため一覧には出る。
- `google-japanese-ime`は手動インストールで管理対象外(`packages.toml`に書かない)。

## macOS defaults

`conf.d/macos.toml`を編集して適用する。

```sh
mise bootstrap macos defaults apply --dry-run
mise bootstrap macos defaults apply
mise bootstrap macos defaults status
```

- キーはhttps://macos-defaults.com/で確認
- Dock/Finderは再起動が必要。`killall Dock`は`post-defaults` hookで自動実行される

## 一括適用

```sh
# 状態の確認(宣言と実機の乖離を見る。--missingは乖離があればexit 1)
mise bootstrap status
mise bootstrap status --missing

# 適用(packages + macOS defaultsのみ。dotfilesは触らない)
mise bootstrap --only packages,macos-defaults
```

## 注意

- `opencode`は`[tools]`に入れない(registry版はv1系しか取れず、現行v2にダウングレードされるため)。
- 手動で`brew install`したパッケージはHomebrew管理扱いになりmiseが触らなくなる。追加は`packages.toml`に書いて`mise bootstrap packages apply`で入れる。
- 公式ドキュメント: https://mise.jdx.dev/bootstrap.html
