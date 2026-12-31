#!/bin/bash

if [ -d "/root/.cache" ]; then
    find /root/.cache/ -mindepth 1 -delete 2>/dev/null
fi
