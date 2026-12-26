# make             Compile the game (regenerates levels and images if needed)
# make levelmaps   Regenerate Source/LevelMaps.bi if a level has changed
# make images      Regenerate Source/assets/Images.bm if an image has changed
# make game        Compile the game
# make editor      Compile the level editor
# make check       Show which images are missing or in the wrong video mode
#
# make check MODES="her ti83" checks other video modes (compared to EGA).
# Add -B to redo everything (e.g. make -B game). If QB64pe is not in ~/qb64pe:
# make QB64=/path/to/qb64pe

QB64 ?= $(HOME)/qb64pe/qb64pe

# Video modes shown by "make check"
MODES ?= ega cga mcga

SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

# Generated files
LEVELMAPS := Source/LevelMaps.bi
IMAGES    := Source/assets/Images.bm

# What they depend on. The folders are included so that make also notices
# files that are deleted or renamed.
LEVEL_FILES := $(shell find Source/levels -type d -o -name '*.bm')
IMAGE_FILES := $(shell find Source/images -type d -o -name '*.png' -o -name '*.gif' -o -name '*.ico')
CODE_FILES  := $(filter-out $(LEVELMAPS) $(IMAGES), \
	$(wildcard $(foreach ext,bas bi bm,Source/*.$(ext) Source/assets/*.$(ext))))

.PHONY: all levelmaps images game editor check normalize-sprites
.DELETE_ON_ERROR:
# QB64pe uses the same temporary folder for every compilation
.NOTPARALLEL:

all: game

levelmaps: $(LEVELMAPS)
images: $(IMAGES)
game: Source/Dodu
editor: Source/Editor

# Also produces Levels.html and its pictures. The order of the levels, their
# backgrounds and their songs come from LevelMaps.bm, which is edited by hand.
$(LEVELMAPS): $(LEVEL_FILES) Source/LevelMaps.bm Source/Passwords.bm drawlevels.php
	php drawlevels.php

# The code is a dependency because it determines which images are embedded.
# The file is touched since the script leaves it alone if its text is the same,
# even though the contents of an image may have changed.
$(IMAGES): $(IMAGE_FILES) $(CODE_FILES) Source/images/generate-embeds.php
	php Source/images/generate-embeds.php
	@touch $@

# tr removes a control character that QB64pe puts in its error messages
Source/Dodu Source/Editor: Source/%: $(CODE_FILES) $(LEVELMAPS) $(IMAGES)
	@echo "Compiling Source/$*.bas"
	@"$(QB64)" -x -q -m "$(CURDIR)/Source/$*.bas" -o "$(CURDIR)/$@" | tr -d '\001'
	@test "$@" -nt "$(IMAGES)" || { echo "ERROR: $@ was not created"; exit 1; }
	@echo "$@ is ready"

check:
	@php check-assets.php --reference=ega $(MODES)

normalize-sprites:
	find Source/images/ega -name '*.png' \
	    -exec mogrify -alpha off \
	    -transparent '#343434' \
	    -define png:color-type=3 {} +

# Thanks to Claude for cleaning up and extending the original makefile