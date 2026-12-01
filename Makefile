NAME := Kiru
TYPE := APP
SRCS := src/KiruApp.cpp src/KiruWindow.cpp src/AboutWindow.cpp src/VideoPlayer.cpp src/VideoView.cpp src/VideoCutter.cpp
OBJS := $(SRCS:.cpp=.o)
RDEF := resources/Kiru.rdef
RESOURCE_ASSETS := resources/Kiru-about.rgba resources/Kiru-32.icon resources/Kiru-16.icon
RSRC := $(RDEF:.rdef=.rsrc)
CXXFLAGS := -std=c++17 -Wall -Wextra -Werror -Wno-multichar -Isrc
LIBS := -lbe -lmedia -ltracker

# Keep PACKAGE_VERSION in sync with resources/Kiru.rdef and README.md.
PACKAGE_NAME := kiru
PACKAGE_VERSION := 0.19
PACKAGE_REVISION ?= 1
PACKAGE_ARCHITECTURE ?=
HPKG_OUTPUT_DIR ?= $(CURDIR)/dist

.PHONY: all clean install hpkg package check

all: $(NAME)

$(NAME): $(OBJS) $(RSRC)
	$(CXX) $(OBJS) -o $@ $(LIBS)
	xres -o $@ $(RSRC)
	mimeset -f $@

%.o: %.cpp
	$(CXX) $(CXXFLAGS) -c $< -o $@

%.rsrc: %.rdef $(RESOURCE_ASSETS)
	rc -o $@ $<

install: $(NAME)
	mkdir -p /boot/home/config/non-packaged/apps
	cp $(NAME) /boot/home/config/non-packaged/apps/$(NAME)
	mimeset -f /boot/home/config/non-packaged/apps/$(NAME)

hpkg:
	@set -e; \
	command -v package >/dev/null 2>&1 || { \
		echo "The Haiku 'package' command was not found." >&2; \
		echo "Run make hpkg on Haiku with the package tools installed." >&2; \
		exit 1; \
	}; \
	packageRevision="$(PACKAGE_REVISION)"; \
	case "$$packageRevision" in \
		''|*[!0-9]*) \
			echo "PACKAGE_REVISION must be a positive integer." >&2; \
			exit 1; \
			;; \
		0) \
			echo "PACKAGE_REVISION must be greater than zero." >&2; \
			exit 1; \
			;; \
	esac; \
	if [ -n "$(PACKAGE_ARCHITECTURE)" ]; then \
		packageArchitecture="$(PACKAGE_ARCHITECTURE)"; \
	else \
		case "$$(uname -m)" in \
			x86_64) packageArchitecture=x86_64 ;; \
			x86|i386|i486|i586|i686) packageArchitecture=x86 ;; \
			aarch64|arm64) packageArchitecture=arm64 ;; \
			riscv64) packageArchitecture=riscv64 ;; \
			*) \
				echo "Unsupported architecture: $$(uname -m)" >&2; \
				echo "Set PACKAGE_ARCHITECTURE to a valid Haiku package architecture." >&2; \
				exit 1; \
				;; \
		esac; \
	fi; \
	$(MAKE) check; \
	$(MAKE) $(NAME); \
	if [ ! -x "$(NAME)" ]; then \
		echo "The Kiru build did not produce an executable application." >&2; \
		exit 1; \
	fi; \
	packageRoot=$$(mktemp -d "$${TMPDIR:-/tmp}/kiru-package.XXXXXX"); \
	cleanup() { rm -rf "$$packageRoot"; }; \
	trap cleanup EXIT HUP INT TERM; \
	mkdir -p "$$packageRoot/apps"; \
	mkdir -p "$$packageRoot/data/deskbar/menu/Applications"; \
	mkdir -p "$$packageRoot/data/licenses/$(NAME)"; \
	cp "$(NAME)" "$$packageRoot/apps/$(NAME)"; \
	chmod 755 "$$packageRoot/apps/$(NAME)"; \
	cp LICENSE "$$packageRoot/data/licenses/$(NAME)/LICENSE"; \
	ln -s "../../../../apps/$(NAME)" "$$packageRoot/data/deskbar/menu/Applications/$(NAME)"; \
	printf 'name %s\nversion %s-%s\narchitecture %s\nsummary "Fast, keyboard-first video chopping for Haiku"\ndescription "Kiru marks, previews and chops video selections without re-encoding."\npackager "Sikosis <phil@sikosis.com>"\nvendor "Sikosis"\ncopyrights {\n\t"Copyright 2026 Sikosis"\n}\nlicenses {\n\t"MIT"\n}\nprovides {\n\t%s = %s\n\tapp:%s = %s\n}\nrequires {\n\thaiku\n\tcmd:ffmpeg\n}\nurls {\n\t"https://github.com/sikosis/kiru"\n}\n' \
		"$(PACKAGE_NAME)" "$(PACKAGE_VERSION)" "$$packageRevision" "$$packageArchitecture" \
		"$(PACKAGE_NAME)" "$(PACKAGE_VERSION)" "$(NAME)" "$(PACKAGE_VERSION)" \
		> "$$packageRoot/.PackageInfo"; \
	mkdir -p "$(HPKG_OUTPUT_DIR)"; \
	outputDirectory=$$(CDPATH= cd "$(HPKG_OUTPUT_DIR)" && pwd); \
	packagePath="$$outputDirectory/$(PACKAGE_NAME)-$(PACKAGE_VERSION)-$$packageRevision-$$packageArchitecture.hpkg"; \
	if [ -e "$$packagePath" ]; then \
		echo "Package already exists: $$packagePath" >&2; \
		echo "Set PACKAGE_REVISION to a new revision instead of replacing it." >&2; \
		exit 1; \
	fi; \
	package create -C "$$packageRoot" "$$packagePath"; \
	echo "Created $$packagePath"

package: hpkg

check:
	sh tests/smoke.sh

clean:
	rm -f $(OBJS) $(RSRC) $(NAME)
