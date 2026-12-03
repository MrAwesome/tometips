SHELL := /bin/bash

LUA := luajit

# The bundled Handlebars runtime is 4.7.8, so use a matching compiler.
HANDLEBARS ?= npx --yes -p handlebars@4.7.8 handlebars

TOME_GIT_URL := http://git.net-core.org/tome/t-engine4.git

# Use an existing checkout if one is available next to this repository;
# otherwise clone the upstream repository.
TOME_SRC ?= $(firstword $(wildcard ../t-engine4) t-engine4)
export TOME_SRC

RELEASE_VERSIONS := 1.4.9 1.5.9 1.6.0 1.7.4 1.7.6
VERSIONS := $(RELEASE_VERSIONS) master

# GitHub Pages output
PAGES_OUTPUT = ../tometips.github.io

all: $(TOME_SRC) img html/js/templates.js html/js/partials.js json recent

json:
	$(LUA) spoilers.lua $(LUA)

# Generate spoilers for one version, e.g. "make json-1.7.6".
json-%: % html/js/templates.js html/js/partials.js
	scripts/link-local-dlc.sh
	$(LUA) class_spoilers.lua $*
	$(LUA) race_spoilers.lua $*
	$(LUA) talent_spoilers.lua $*
	$(LUA) browse_spoilers.lua $*

html/js/partials.js: html/js/partials/*.handlebars
	$(HANDLEBARS) --min --partial html/js/partials > $@

html/js/templates.js: html/js/templates/*.handlebars
	$(HANDLEBARS) --min html/js/templates > $@

# "make clean" support.  To avoid creating spurious changes, this does not
# delete images.
clean:
	find html/data -mindepth 1 -maxdepth 1 -not -name README.txt | xargs rm -rf
	rm -f html/js/templates.js html/js/partials.js

# Cleaner than clean.  This *does* delete images.
clean-all: clean
	rm -rf html/img/talents/*.png html/img/talents/*/*.png

publish:
	test -d $(PAGES_OUTPUT)
	rsync --recursive --times --exclude=*.handlebars --exclude=*.swp --delete --verbose html/* $(PAGES_OUTPUT)

# Changes from one version to the next
changes.mk: Makefile scripts/make-changes-mk.sh
	scripts/make-changes-mk.sh $(VERSIONS) > $@
-include changes.mk

# Convert and publish images.
img: $(TOME_SRC) dlc
	scripts/prepare-img.sh

# Pretty-prints each of the JSON files.
pretty: html/data/$(VERSION)
	for file in $$(find html -name '*.json'); do python -mjson.tool $$file > $$file.tmp && mv $$file.tmp $$file; done

# git shortcuts to automate maintenance of the local source tree
$(TOME_SRC):
	git clone $(TOME_GIT_URL) $(TOME_SRC)

# git shortcut - git pull
pull:
	cd $(TOME_SRC) && \
		git remote set-url origin $(TOME_GIT_URL) && \
		git checkout master && \
		git pull
	@# Mark html/data/master/* as needing updating
	touch master

# Symlinks and working copies
master:
	scripts/link-master-src.sh

$(RELEASE_VERSIONS):
	scripts/copy-tag-src.sh $@

dlc: $(VERSIONS)
	scripts/link-local-dlc.sh
	touch dlc

.PHONY: clean pretty img pull publish

