#!/usr/bin/env bash

set -euo pipefail

# Cria arquivo temporário
touch .gitkeep

git add .gitkeep
git commit -m "Initial commit"

git branch -M Main

for branch in Staging Dev Main-R Dev-R; do
    git branch "$branch"
done

git push --all -u origin

# Remove o arquivo temporário
git rm .gitkeep
git commit -m "Remove bootstrap file"

git push


