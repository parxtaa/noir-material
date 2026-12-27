#!/usr/bin/env bash
# Puts back the desktop you had before the first install. Same as the noir-undo command.
exec bash "$(dirname "$(readlink -f "$0")")/lib/noir-undo" "$@"
