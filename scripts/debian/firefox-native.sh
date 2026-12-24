#!/bin/bash

PIPE="/data/data/com.termux/files/home/.ff-launch.pipe"

if [ ! -p "$PIPE" ]; then
    echo "Firefox bridge is not running: $PIPE"
    exit 1
fi

printf 'firefox\n' > "$PIPE"
