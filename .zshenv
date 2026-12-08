### ZDOTDIR
# ZDOTDIRが継承されていると ~/.zshenv は読まれないため、ここで明示的に読み込む
export ZDOTDIR="$HOME/.config/zsh"
. "$ZDOTDIR/.zshenv"
