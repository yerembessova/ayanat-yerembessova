#!/usr/bin/env bash
set -euo pipefail

# Usage: ./bandit.sh <level>

if [ "$#" -ne 1 ]; then
    echo "Error: Level number is required. Usage: $0 <0-12>" >&2
    exit 1
fi

level="$1"

if ! [[ "$level" =~ ^[0-9]+$ ]] || [ "$level" -lt 0 ] || [ "$level" -gt 12 ]; then
    echo "Error: Level must be a number between 0 and 12." >&2
    exit 1
fi

user="bandit${level}"
ssh "${user}@bandit.labs.overthewire.org" -p 2220
