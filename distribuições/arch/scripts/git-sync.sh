#!/bin/bash

cd /mnt/dados/linux || exit 1

git status
git add --all

git commit -m "updating file"
git push -u origin main

