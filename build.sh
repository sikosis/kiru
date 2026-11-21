#!/bin/bash

clear
cd '/boot/home/projects/kiru/' || exit 1

if ! command -v hum >/dev/null 2>&1; then
	echo "This build file requires hum." >&2
	exit 127
fi

if [ ! -x /boot/home/projects/ttfx-haiku/ttfx ]; then
	echo "This build file requires TTFX at /boot/home/projects/ttfx-haiku/ttfx." >&2
	exit 127
fi

echo "
▗▖ ▗▖▗▄▄▄▖▗▄▄▖ ▗▖ ▗▖
▐▌▗▞▘  █  ▐▌ ▐▌▐▌ ▐▌
▐▛▚▖   █  ▐▛▀▚▖▐▌ ▐▌
▐▌ ▐▌▗▄█▄▖▐▌ ▐▌▝▚▄▞▘
	Builder v0.3" | /boot/home/projects/ttfx-haiku/ttfx --random-effect
echo ""

if hum confirm "Continue?"; then

	if [ -x /boot/home/config/non-packaged/apps/Shinko ]; then
		/boot/home/config/non-packaged/apps/Shinko "$PWD" &
		shinko_team=$!
		trap '/boot/home/config/non-packaged/apps/Shinko --quit "$shinko_team"' EXIT
	fi

	hum spin --title "Updating..." -- git pull
	git show --name-status --oneline

	hum style --foreground "#15616d" --bold "==> Step 1: Make Clean"
	make clean

	hum style --foreground "#ffecd1" --bold "==> Step 2: Make"
	make

	hum style --foreground "#001524" --bold "==> Step 3: Run / Test"
	./Kiru

	hum style --foreground "#001524" --bold "==> Step 4: Install"
	make install

	hum style --foreground "#001524" --bold "==> Step 5: Pack"
	make hpkg

fi
