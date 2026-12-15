# ~/.config での作業について

## dotfiles

- このディレクトリ以下は yadm（git work-tree = $HOME）で管理している。
  リポジトリ: ~/.local/share/yadm/repo.git
  リモート: git@github.com:fuchami/dotfiles.git
- git 操作は yadm を使う（yadm status / add / commit / diff）。git init はしない。
- コミットメッセージは Conventional Commits（type(scope): 日本語）。
