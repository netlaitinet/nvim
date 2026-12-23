#!/usr/bin/env bash
find "$HOME" -type d -name .git -prune -print0 2>/dev/null |
	while IFS= read -r -d '' gitdir; do
		zoxide add "${gitdir%/.git}"
	done
