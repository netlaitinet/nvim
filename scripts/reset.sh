#!/bin/sh

rm -rf ~/.cache/nvim ~/.local/share/nvim ~/.local/state/nvim
rm -rf ~/.config/nvim
ln -s ~/nvim ~/.config
nvim
