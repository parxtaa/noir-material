#!/usr/bin/env bash
# Run by noir-undo, which also puts the old lock screen settings back.
D="$HOME/.local/share"; W="$D/plasma/wallpapers/local.noir.lock"
[ ! -e "$W" ] || { O="$D/noir-desktop/replaced-lock-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$O"; mv "$W" "$O/"; }
! grep -qs "^# BEGIN Noir Material" /etc/plasmalogin.conf || echo "To put the login screen back too, run: sudo noir-login-undo"
