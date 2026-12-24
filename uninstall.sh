#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Puts back what install.sh replaced and removes what it added.
set -euo pipefail
quiet=0; [ "${1:-}" != --quiet ] || quiet=1
say() { [ "$quiet" = 1 ] || echo "$@"; }

conf=${XDG_CONFIG_HOME:-$HOME/.config}
state=${XDG_STATE_HOME:-$HOME/.local/state}/free-palestine-terminal
[ -e "$state/files" ] || { echo "Nothing to undo: the theme is not installed."; exit 0; }

while IFS=$'\t' read -r n file; do
	# A file you edited since then is kept next to the restored one.
	if [ -e "$file" ] && ! cmp -s -- "$file" "$state/installed/$n"; then
		mv -- "$file" "$file.free-palestine-edited"
		echo "You had edited $file, your version is now $file.free-palestine-edited"
	fi
	rm -f -- "$file"
	if [ -e "$state/backup/$n" ] || [ -L "$state/backup/$n" ]; then
		cp -a -- "$state/backup/$n" "$file"
	else
		rmdir -- "$(dirname -- "$file")" 2>/dev/null || true
	fi
done <"$state/files"

if [ -e "$state/konsole-profile" ]; then
	kw=$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)
	kr=$(command -v kreadconfig6 || command -v kreadconfig5 || true)
	now=$("$kr" --file "$conf/konsolerc" --group 'Desktop Entry' --key DefaultProfile)
	old=$(cat "$state/konsole-profile")
	# Only if you have not picked another profile yourself in the meantime.
	case "$now" in FreePalestine-*)
		if [ -n "$old" ]; then
			"$kw" --file "$conf/konsolerc" --group 'Desktop Entry' --key DefaultProfile "$old"
		else
			"$kw" --file "$conf/konsolerc" --group 'Desktop Entry' --key DefaultProfile --delete
		fi ;;
	esac
fi
rm -rf -- "$state"
say "Done. Everything is back as it was. Open a new terminal."
