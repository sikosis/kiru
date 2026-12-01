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
	grep -Fq "$key" src/*.cpp src/*.h
done

grep -Fq 'SetModificationMessage(new BMessage(MSG_SCRUB))' src/KiruWindow.cpp
grep -Fq 'new BMessage(MSG_TICK), fTickInterval, 1' src/KiruWindow.cpp
grep -Fq 'fPlayer.Seek(position, precise)' src/KiruWindow.cpp
grep -Fq 'fVideoTrack->CurrentFrame() >= totalFrames' src/VideoPlayer.cpp
grep -Fq 'KiruWindow::DispatchMessage(BMessage* message, BHandler* handler)' src/KiruWindow.cpp
grep -Fq "case 'i':" src/KiruWindow.cpp
grep -Fq "case 'o':" src/KiruWindow.cpp
grep -Fq "case 'l':" src/KiruWindow.cpp
grep -Fq 'action = MSG_OPEN;' src/KiruWindow.cpp
grep -Fq '(keyModifiers & B_SHIFT_KEY) != 0' src/KiruWindow.cpp
grep -Fq '"open", "Load  L"' src/KiruWindow.cpp
grep -Fq '"Shortcuts: L Load' src/KiruWindow.cpp
grep -Fq 'Open in MediaPlayer' src/KiruWindow.cpp
grep -Fq 'Open in Player' src/KiruWindow.cpp
grep -Fq 'application/x-vnd.vlc' src/KiruWindow.cpp
grep -Fq 'application/x-vnd.videolan-vlc' src/KiruWindow.cpp
grep -Fq 'VLCIsInstalled()' src/KiruWindow.cpp
grep -Fq 'FindExecutable("vlc", reference)' src/KiruWindow.cpp
grep -Fq '/boot/system/bin/vlc' src/KiruWindow.cpp
grep -Fq 'OpenInVLC(output)' src/KiruWindow.cpp
grep -Fq 'be_roster->Launch(&applicationReference, 1, arguments)' src/KiruWindow.cpp
grep -Fq 'MSG_SHOW_CUT_FINISHED' src/KiruWindow.cpp
grep -Fq 'click for options' src/KiruWindow.cpp
grep -Fq 'Show in Tracker' src/KiruWindow.cpp
grep -Fq 'application/x-vnd.Haiku-MediaPlayer' src/KiruWindow.cpp
grep -Fq 'application/x-vnd.Be-TRAK' src/KiruWindow.cpp
grep -Fq 'FFmpegIsInstalled()' src/KiruApp.cpp
grep -Fq 'application/x-vnd.Haiku-Terminal' src/KiruApp.cpp
grep -Fq 'pkgman install ffmpeg' src/KiruApp.cpp
grep -Fq 'execlp("ffmpeg"' src/VideoCutter.cpp
grep -Fq 'resource app_signature "application/x-vnd.sikosis-kiru"' resources/Kiru.rdef
grep -Fq 'middle = 1,' resources/Kiru.rdef
grep -Fq 'minor = 9,' resources/Kiru.rdef
grep -Fq 'long_info = "Kiru v0.19' resources/Kiru.rdef
grep -Fq '"Version v0.19"' src/AboutWindow.cpp
grep -Fq 'img.shields.io/badge/version-v0.19' README.md
grep -Fq 'Updated: 14th October 2026' src/AboutWindow.cpp
grep -q 'BEOS:L:STD_ICON' resources/Kiru.rdef
grep -q 'BEOS:M:STD_ICON' resources/Kiru.rdef
grep -q 'KIRU:ABOUT_ICON' resources/Kiru.rdef
grep -Fq 'import "Kiru-about.rgba"' resources/Kiru.rdef
grep -Fq 'import "Kiru-32.icon"' resources/Kiru.rdef
grep -Fq 'import "Kiru-16.icon"' resources/Kiru.rdef
grep -Fq 'mimeset -f /boot/home/config/non-packaged/apps/$(NAME)' Makefile
grep -Fq 'PACKAGE_VERSION := 0.19' Makefile
grep -Fq 'HPKG_OUTPUT_DIR ?= $(CURDIR)/dist' Makefile
grep -Fq 'hpkg:' Makefile
grep -Fq '$(MAKE) check' Makefile
grep -Fq 'cmd:ffmpeg' Makefile
grep -Fq 'data/deskbar/menu/Applications' Makefile
grep -Fq 'package create -C "$$packageRoot" "$$packagePath"' Makefile
grep -Fq 'package: hpkg' Makefile
grep -Fq 'make hpkg' README.md
grep -Fq 'HPKG_OUTPUT_DIR' README.md
grep -Fq 'dist/kiru-0.19-1-<architecture>.hpkg' README.md
if grep -Fq 'build-hpkg.sh' README.md Makefile; then
	echo "Stale build-hpkg.sh references found" >&2
	exit 1
fi
grep -q 'B_NOT_RESIZABLE' src/AboutWindow.cpp
if grep -Eq 'resource vector_icon|BIconUtils::GetVectorIcon' resources/Kiru.rdef src/AboutWindow.cpp; then
	echo "Invalid HVIF runtime path found" >&2
	exit 1
fi
grep -Fq "LoadResource('KICO', 102" src/AboutWindow.cpp
grep -Fq 'ui_color(B_PANEL_BACKGROUND_COLOR)' src/AboutWindow.cpp
grep -Fq 'luminance < 128' src/AboutWindow.cpp
grep -Fq 'B_LARGE_ICON_TYPE, 101' src/AboutWindow.cpp
grep -Fq 'B_TRANSPARENT_MAGIC_CMAP8' src/AboutWindow.cpp
grep -q 'Designed by Sikosis' src/AboutWindow.cpp
grep -q 'Creation Date: 4th October 2026' src/AboutWindow.cpp

if grep -En '^[[:space:]]*// (TODO|FIXME)' src/*.cpp src/*.h; then
	echo "Unresolved TODO or FIXME found" >&2
	exit 1
fi

if grep -Fq 'Seek(start, true)' src/KiruWindow.cpp; then
	echo "Preview still performs a blocking precise reseek" >&2
	exit 1
fi

echo "Kiru smoke checks passed."
