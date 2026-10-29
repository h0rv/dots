#!/usr/bin/env sh

set -e

PI_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if ! command -v pi >/dev/null 2>&1; then
	echo "pi is not installed or not on PATH"
	exit 1
fi

pi update --extensions
npm install --prefix "$PI_DIR/agent/extensions/web" --silent
