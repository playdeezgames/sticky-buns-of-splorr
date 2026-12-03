ODIN = $(HOME)/ODIN/odin
ODIN_FLAGS = -vet -strict-style -o:speed

# Odin port (see odin/): `make odin-web` -> odin/web/ (serve with: python3 -m http.server -d odin/web)
.PHONY: odin-native odin-web odin-check odin-dist
odin-native:
	$(ODIN) build odin $(ODIN_FLAGS) -out:odin/sbos
odin-web:
	$(ODIN) build odin $(ODIN_FLAGS) -target:js_wasm32 -out:odin/web/sbos.wasm
	cp "$$($(ODIN) root)/core/sys/wasm/js/odin.js" odin/web/odin.js
odin-check: odin-native
	odin/sbos --check

# Release bundle for itch.io (HTML5): dist/web/ holds index.html, odin.js, sbos.wasm and the font credit.
odin-dist: odin-web
	rm -rf dist/web && mkdir -p dist/web
	cp odin/web/index.html odin/web/odin.js odin/web/sbos.wasm odin/web/lootlocker.js dist/web/
	cp odin/NOTICES.txt dist/web/NOTICES.txt
