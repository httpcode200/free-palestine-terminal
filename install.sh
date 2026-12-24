#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Installs the theme for the current user. Anything it replaces is backed up first.
set -euo pipefail

usage() {
	cat <<'U'
Usage: bash install.sh [options]
  --light            cream background instead of dark green
  --caption "TEXT"   small text under the big letters (default: your distribution)
  --only-fastfetch   start screen only, leave Konsole and fish alone
  -h, --help         this text
U
}

look=dark caption='' only=0
while [ $# -gt 0 ]; do
	case "$1" in
	--light) look=light ;;
	--caption) [ $# -gt 1 ] || { usage; exit 2; }; caption=$2; shift ;;
	--only-fastfetch) only=1 ;;
	-h | --help) usage; exit 0 ;;
	*) echo "Unknown option: $1"; usage; exit 2 ;;
	esac
	shift
done

[ "$(id -u)" -ne 0 ] || { echo "Run this as your normal user, without sudo."; exit 1; }
command -v fastfetch >/dev/null || { echo "fastfetch is not installed. See \"Install with dependencies\" in README.md."; exit 1; }
need=2.49.0
have=$(fastfetch --version | grep -oE '[0-9]+(\.[0-9]+)+' | head -n 1 || true)
if [ "$(printf '%s\n%s\n' "$need" "$have" | sort -V | head -n 1)" != "$need" ]; then
	echo "fastfetch ${have:-?} is too old, this needs $need or newer. See \"Install with dependencies\" in README.md."
	exit 1
fi

here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
conf=${XDG_CONFIG_HOME:-$HOME/.config}
data=${XDG_DATA_HOME:-$HOME/.local/share}
state=${XDG_STATE_HOME:-$HOME/.local/state}/free-palestine-terminal

# Already installed: put the original files back first, so the backup stays the original one.
[ ! -e "$state/files" ] || bash "$here/uninstall.sh" --quiet
mkdir -p "$state/backup" "$state/installed"
: >"$state/files"

n=0
put() { # source, destination
	n=$((n + 1))
	if [ -e "$2" ] || [ -L "$2" ]; then cp -a -- "$2" "$state/backup/$n"; fi
	printf '%s\t%s\n' "$n" "$2" >>"$state/files"
	mkdir -p -- "$(dirname -- "$2")"
	rm -f -- "$2"
	cp -- "$1" "$2"
	cp -- "$1" "$state/installed/$n"
}

# The caption is centred under the letters, so its column depends on its length.
if [ -z "$caption" ]; then
	caption=$(. /etc/os-release 2>/dev/null && echo "${NAME:-}" || true)
	[ "$caption" != "CachyOS" ] && [ "$caption" != "CachyOS Linux" ] || caption='cachy os'
	caption="- ${caption:-linux} -"
	caption=${caption,,}
fi
caption=${caption//[\\\"\{\}[:cntrl:]]/}
caption=${caption:0:60}
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
CAPTION=$caption CAPLEN=${#caption} awk '
	BEGIN { new = ENVIRON["CAPTION"]; len = ENVIRON["CAPLEN"] + 0 }
	{
		at = index($0, "- cachy os -")
		if (at) {
			head = substr($0, 1, at - 1); tail = substr($0, at + 12)
			if (match(head, /\[[0-9]+G[^G]*$/)) {
				piece = substr(head, RSTART); col = substr(piece, 2) + 0
				rest = piece; sub(/^\[[0-9]+G/, "", rest)
				col = col + 6 - int(len / 2)
				$0 = substr(head, 1, RSTART - 1) "[" col "G" rest new tail
			}
		}
		print
	}' "$here/fastfetch/$look.jsonc" >"$tmp/config.jsonc"

put "$tmp/config.jsonc" "$conf/fastfetch/config.jsonc"
put "$here/fastfetch/$look-small.jsonc" "$conf/fastfetch/small.jsonc"
echo "Start screen: installed."

if [ "$only" = 0 ] && command -v konsole >/dev/null; then
	put "$here/konsole/FreePalestine-$look.colorscheme" "$data/konsole/FreePalestine-$look.colorscheme"
	put "$here/konsole/FreePalestine-$look.profile" "$data/konsole/FreePalestine-$look.profile"
	kw=$(command -v kwriteconfig6 || command -v kwriteconfig5 || true)
	kr=$(command -v kreadconfig6 || command -v kreadconfig5 || true)
	if [ -n "$kw" ] && [ -n "$kr" ]; then
		"$kr" --file "$conf/konsolerc" --group 'Desktop Entry' --key DefaultProfile >"$state/konsole-profile"
		"$kw" --file "$conf/konsolerc" --group 'Desktop Entry' --key DefaultProfile "FreePalestine-$look.profile"
		echo "Konsole: installed and set as the default profile."
	else
		echo "Konsole: installed. Choose \"Free Palestine ($look)\" in Settings > Manage Profiles."
	fi
fi

if [ "$only" = 0 ] && command -v fish >/dev/null; then
	put "$here/fish/colors-$look.fish" "$conf/fish/conf.d/free-palestine.fish"
	put "$here/fish/prompt-$look.fish" "$conf/fish/functions/fish_prompt.fish"
	put "$here/fish/fastfetch.fish" "$conf/fish/functions/fastfetch.fish"
	# Skip the greeting when something already shows fastfetch at startup.
	if [ ! -e "$conf/fish/functions/fish_greeting.fish" ] && ! grep -qsE '^[^#]*(fastfetch|cachyos-config)' "$conf/fish/config.fish"; then
		put "$here/fish/fish_greeting.fish" "$conf/fish/functions/fish_greeting.fish"
	fi
	echo "fish: installed."
fi

if command -v fc-list >/dev/null && [ -z "$(fc-list : family | grep -i 'nerd font' || true)" ]; then
	echo "Note: no Nerd Font found, so the small icons may show as boxes. The Konsole profile expects \"MesloLGS Nerd Font Mono\"."
fi
echo
echo "Done. Close your terminal windows and open a new one, at least 150 columns by 40 rows."
echo "To undo everything: bash \"$here/uninstall.sh\""
