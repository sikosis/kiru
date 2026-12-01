#!/bin/sh
set -eu

required="README.md LICENSE Makefile resources/Kiru.png resources/Kiru-about.rgba resources/Kiru-32.icon resources/Kiru-16.icon resources/Kiru.rdef src/KiruApp.cpp src/KiruWindow.cpp src/AboutWindow.cpp src/VideoPlayer.cpp src/VideoCutter.cpp"
for file in $required; do
	test -s "$file"
done
test ! -e build-hpkg.sh

test "$(wc -c < resources/Kiru-about.rgba)" -eq 16384
test "$(wc -c < resources/Kiru-32.icon)" -eq 1024
test "$(wc -c < resources/Kiru-16.icon)" -eq 256

for key in MSG_MARK_IN MSG_MARK_OUT MSG_TOGGLE_PLAY MSG_CUT; do
	rg -q "$key" src
done

rg -Fq 'SetModificationMessage(new BMessage(MSG_SCRUB))' src/KiruWindow.cpp
rg -Fq 'new BMessage(MSG_TICK), fTickInterval, 1' src/KiruWindow.cpp
rg -Fq 'fPlayer.Seek(position, precise)' src/KiruWindow.cpp
rg -Fq 'fVideoTrack->CurrentFrame() >= totalFrames' src/VideoPlayer.cpp
rg -Fq 'KiruWindow::DispatchMessage(BMessage* message, BHandler* handler)' src/KiruWindow.cpp
rg -Fq "case 'i':" src/KiruWindow.cpp
rg -Fq "case 'o':" src/KiruWindow.cpp
rg -Fq "case 'l':" src/KiruWindow.cpp
rg -Fq 'action = MSG_OPEN;' src/KiruWindow.cpp
rg -Fq '(keyModifiers & B_SHIFT_KEY) != 0' src/KiruWindow.cpp
rg -Fq '"open", "Load  L"' src/KiruWindow.cpp
rg -Fq '"Shortcuts: L Load' src/KiruWindow.cpp
rg -Fq 'Open in MediaPlayer' src/KiruWindow.cpp
rg -Fq 'Open in Player' src/KiruWindow.cpp
rg -Fq 'application/x-vnd.vlc' src/KiruWindow.cpp
rg -Fq 'application/x-vnd.videolan-vlc' src/KiruWindow.cpp
rg -Fq 'VLCIsInstalled()' src/KiruWindow.cpp
rg -Fq 'FindExecutable("vlc", reference)' src/KiruWindow.cpp
rg -Fq '/boot/system/bin/vlc' src/KiruWindow.cpp
rg -Fq 'OpenInVLC(output)' src/KiruWindow.cpp
rg -Fq 'be_roster->Launch(&applicationReference, 1, arguments)' src/KiruWindow.cpp
rg -Fq 'MSG_SHOW_CUT_FINISHED' src/KiruWindow.cpp
rg -Fq 'click for options' src/KiruWindow.cpp
rg -Fq 'Show in Tracker' src/KiruWindow.cpp
rg -Fq 'application/x-vnd.Haiku-MediaPlayer' src/KiruWindow.cpp
rg -Fq 'application/x-vnd.Be-TRAK' src/KiruWindow.cpp
rg -Fq 'FFmpegIsInstalled()' src/KiruApp.cpp
rg -Fq 'application/x-vnd.Haiku-Terminal' src/KiruApp.cpp
rg -Fq 'pkgman install ffmpeg' src/KiruApp.cpp
rg -q 'execlp\("ffmpeg"' src/VideoCutter.cpp
rg -q 'resource app_signature "application/x-vnd.sikosis-kiru"' resources/Kiru.rdef
rg -Fq 'middle = 1,' resources/Kiru.rdef
rg -Fq 'minor = 9,' resources/Kiru.rdef
rg -Fq 'long_info = "Kiru v0.19' resources/Kiru.rdef
rg -Fq '"Version v0.19"' src/AboutWindow.cpp
rg -Fq 'img.shields.io/badge/version-v0.19' README.md
rg -Fq 'Updated: 14th October 2026' src/AboutWindow.cpp
rg -q 'BEOS:L:STD_ICON' resources/Kiru.rdef
rg -q 'BEOS:M:STD_ICON' resources/Kiru.rdef
rg -q 'KIRU:ABOUT_ICON' resources/Kiru.rdef
rg -Fq 'import "Kiru-about.rgba"' resources/Kiru.rdef
rg -Fq 'import "Kiru-32.icon"' resources/Kiru.rdef
rg -Fq 'import "Kiru-16.icon"' resources/Kiru.rdef
rg -Fq 'mimeset -f /boot/home/config/non-packaged/apps/$(NAME)' Makefile
rg -Fq 'PACKAGE_VERSION := 0.19' Makefile
rg -Fq 'HPKG_OUTPUT_DIR ?= $(CURDIR)/dist' Makefile
rg -Fq 'hpkg:' Makefile
rg -Fq '$(MAKE) check' Makefile
rg -Fq 'cmd:ffmpeg' Makefile
rg -Fq 'data/deskbar/menu/Applications' Makefile
rg -Fq 'package create -C "$$packageRoot" "$$packagePath"' Makefile
rg -Fq 'package: hpkg' Makefile
rg -Fq 'make hpkg' README.md
rg -Fq 'HPKG_OUTPUT_DIR' README.md
rg -Fq 'dist/kiru-0.19-1-<architecture>.hpkg' README.md
if rg -Fq 'build-hpkg.sh' README.md Makefile; then
	echo "Stale build-hpkg.sh references found" >&2
	exit 1
fi
rg -q 'B_NOT_RESIZABLE' src/AboutWindow.cpp
if rg -q 'resource vector_icon|BIconUtils::GetVectorIcon' resources/Kiru.rdef src/AboutWindow.cpp; then
	echo "Invalid HVIF runtime path found" >&2
	exit 1
fi
rg -Fq "LoadResource('KICO', 102" src/AboutWindow.cpp
rg -Fq 'ui_color(B_PANEL_BACKGROUND_COLOR)' src/AboutWindow.cpp
rg -Fq 'luminance < 128' src/AboutWindow.cpp
rg -Fq 'B_LARGE_ICON_TYPE, 101' src/AboutWindow.cpp
rg -Fq 'B_TRANSPARENT_MAGIC_CMAP8' src/AboutWindow.cpp
rg -q 'Designed by Sikosis' src/AboutWindow.cpp
rg -q 'Creation Date: 4th October 2026' src/AboutWindow.cpp

if rg -n '^\s*// TODO|^\s*// FIXME' src; then
	echo "Unresolved TODO or FIXME found" >&2
	exit 1
fi

if rg -Fq 'Seek(start, true)' src/KiruWindow.cpp; then
	echo "Preview still performs a blocking precise reseek" >&2
	exit 1
fi

echo "Kiru smoke checks passed."
