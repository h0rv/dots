#!/usr/bin/env sh

set -e

PI_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

npx --yes oxfmt --check "$PI_DIR"
npx --yes oxlint "$PI_DIR"
