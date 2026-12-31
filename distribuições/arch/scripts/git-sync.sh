#!/bin/bash

cd /mnt/dados/linux || exit 1

git status
git add --all

if git commit -m "updating file"; then
    git push -u origin main
fi
