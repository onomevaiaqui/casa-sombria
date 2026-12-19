#!/bin/bash
set -eu
cd "$(dirname "$0")/../../.."
export GIT_TERMINAL_PROMPT=0
test "$(git branch --show-current)" = main || { echo 'Use a branch main.'; exit 1; }
git add -- Godot PC .gitignore
if ! git diff --cached --quiet -- Godot PC .gitignore; then
    git commit -m "A Última Entrega • $(date +%F-%Hh%M)" -- Godot PC .gitignore
fi
git push origin main
