#!/bin/sh
set -eu

applicationName="Kiru"
packageName="kiru"
packageVersion="0.19"
packageRevision="${PACKAGE_REVISION:-1}"
scriptDirectory=$(CDPATH= cd "$(dirname "$0")" && pwd)
outputDirectory="${1:-$scriptDirectory/dist}"

if ! command -v package >/dev/null 2>&1; then
	echo "The Haiku 'package' command was not found." >&2
	echo "Run this script on Haiku with the package tools installed." >&2
	exit 1
fi

if [ -n "${PACKAGE_ARCHITECTURE:-}" ]; then
	packageArchitecture=$PACKAGE_ARCHITECTURE
else
	case "$(uname -m)" in
		x86_64)
			packageArchitecture=x86_64
			;;
		x86|i386|i486|i586|i686)
			packageArchitecture=x86
			;;
		aarch64|arm64)
			packageArchitecture=arm64
			;;
		riscv64)
			packageArchitecture=riscv64
			;;
		*)
			echo "Unsupported architecture: $(uname -m)" >&2
			echo "Set PACKAGE_ARCHITECTURE to a valid Haiku package architecture." >&2
			exit 1
			;;
	esac
fi

case "$packageRevision" in
	''|*[!0-9]*)
		echo "PACKAGE_REVISION must be a positive integer." >&2
		exit 1
		;;
	0)
		echo "PACKAGE_REVISION must be greater than zero." >&2
		exit 1
		;;
esac

cd "$scriptDirectory"
make check
make

if [ ! -x "$applicationName" ]; then
	echo "The Kiru build did not produce an executable application." >&2
	exit 1
fi

packageRoot=$(mktemp -d "${TMPDIR:-/tmp}/kiru-package.XXXXXX")
cleanup() {
	rm -rf "$packageRoot"
}
trap cleanup EXIT HUP INT TERM

mkdir -p "$packageRoot/apps"
mkdir -p "$packageRoot/data/deskbar/menu/Applications"
mkdir -p "$packageRoot/data/licenses/$applicationName"
cp "$applicationName" "$packageRoot/apps/$applicationName"
chmod 755 "$packageRoot/apps/$applicationName"
cp LICENSE "$packageRoot/data/licenses/$applicationName/LICENSE"
ln -s "../../../../apps/$applicationName" \
	"$packageRoot/data/deskbar/menu/Applications/$applicationName"

cat > "$packageRoot/.PackageInfo" <<EOF
name $packageName
version $packageVersion-$packageRevision
architecture $packageArchitecture
summary "Fast, keyboard-first video chopping for Haiku"
description "Kiru marks, previews and chops video selections without re-encoding."
packager "Sikosis <phil@sikosis.com>"
vendor "Sikosis"
copyrights {
	"Copyright 2026 Sikosis"
}
licenses {
	"MIT"
}
provides {
	$packageName = $packageVersion
	app:$applicationName = $packageVersion
}
requires {
	haiku
	cmd:ffmpeg
}
urls {
	"https://github.com/sikosis/kiru"
}
EOF

mkdir -p "$outputDirectory"
outputDirectory=$(CDPATH= cd "$outputDirectory" && pwd)
packagePath="$outputDirectory/$packageName-$packageVersion-$packageRevision-$packageArchitecture.hpkg"
if [ -e "$packagePath" ]; then
	echo "Package already exists: $packagePath" >&2
	echo "Set PACKAGE_REVISION to a new revision instead of replacing it." >&2
	exit 1
fi
package create -C "$packageRoot" "$packagePath"

echo "Created $packagePath"
