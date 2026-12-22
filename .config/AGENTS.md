# ~/.configでの作業について

## dotfiles

- このディレクトリ以下はyadm管理(git work-tree=$HOME、リモートはgithub.com/fuchami/dotfilesでPUBLIC)。
- git操作はyadmを使う（yadm status / add / commit / diff）。git initはしない。
- コミットメッセージはConventional Commits（type(scope): 日本語）。
- 設定はmacOSとLinuxの両方で使う。OS固有のパス・コマンドを前提にせず、両方で動く形にする。片方でしか確認できない場合は未確認と明記する。
