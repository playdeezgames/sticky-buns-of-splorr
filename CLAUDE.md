# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

"Sticky Buns of SPLORR!!": a small chess-themed roguelike (a knight moves on an 8x8 board, eats sticky buns, fights pawns and a bishop, checks buttholes, shops). Written in C++20 on SDL2 (Emscripten for the web) in early 2026, ported to Odin (native SDL2 and `js_wasm32`) on October 16, 2026. **The Odin port in `odin/` is the only code.** The C++ original (`src/`, the Makefile's `all` target, `custom.html`, `.vscode/`), its font `romfont8x8.png` (provenance unresolved, never shipped by the Odin build) and the old cover `ss/cover.png` were removed on December 3, 2026 under the vault's Release standard dead-code rule; they are in git history at `4e57c44` (`git show 4e57c44:src/roomstate.cpp`). `README.md` is the original's feature checklist.

The user's knowledge base is the vault at `/home/yermom/git/bok-of-splorr/splorr` (read `Home.md` first; this game's note is `Games/Sticky Buns of SPLORR!!.md`).

**Never `git push`, run `tools/ship.sh --push`, `shippit.sh --push` or `butler push` unless the user explicitly says so**; "push" always means `git push`, "ship" always means itch.io. Ships go through Coxswain (`ship_today` first; one a day).

## Odin port

`odin/` (package `sbos`) is the game. The C++ original stays the reference for behaviour (in git history at `4e57c44`). Done: data model + world init (`types/world/rng.odin`), text framebuffer + platform-neutral `render_to_rgba` (`framebuffer/render.odin`; glyphs are the DINOBYTE font packed into `font_data.odin` by `odin/tools/gen_font.py` from `odin/assets/dinobyte/dbyte_1x.png`, CC BY 4.0 by mby, credit in `odin/assets/dinobyte/NOTICE.txt` — ship that notice with any release; cells are 6x8 so the frame is 240x200, not 320x200), `RoomState` (`room.odin`), command queue/state machine (`game.odin`) and the native SDL2 loop (`platform_sdl.odin`, `#+build !js`). Game menu and shoppe live in `menus.odin` (one shared `Menu_State` widget). All gameplay is ported, and the web build works: `platform_js.odin` (`#+build js`) exports `step` for odin.js's rAF loop and blits `render_to_rgba` output through a custom `sbos.present` import defined in `odin/web/index.html` (plain 2D canvas, no WebGL/SDL; ~320 KB wasm). `check.odin`/`main_native.odin`/`platform_sdl.odin` are `#+build !js`. Handles are `distinct int` ids into flat arrays in `World`; stats are `[Statistic_Type]Stat`.

```bash
make odin-web      # builds odin/web/sbos.wasm + copies odin.js; serve odin/web over http and open index.html
make odin-dist     # release bundle in dist/web (page, odin.js, wasm, NOTICES.txt)
bash shippit.sh    # = tools/ship.sh: test, build, zip; pushes to itch ONLY with --push (never run --push unless the user says so)
python3 tools/make_cover.py   # regenerates assets/cover.png (630x500) and assets/screenshots/ from the game's own renderer
make odin-native   # ./odin/sbos;  make odin-check runs the headless bot
~/ODIN/odin run odin -vet -strict-style -out:<somewhere>             # play (SDL2)
~/ODIN/odin run odin -vet -strict-style -o:speed -out:<somewhere> -- --check [frame.ppm]   # headless: world checks + 5000-tick random bot, optional PPM dump
```

Preserved C++ quirks: `AddXP` adds the XP goal to itself (goal doubles per level). Deliberate deviations: menu/shoppe items are cleared on every exit and after each purchase (C++ kept stale offers, so the shoppe could sell things the avatar could no longer afford); `world_clear` clears everything (C++ only cleared boards), and out-of-range framebuffer writes are clipped.

Release layout follows the vault's Release standard: page copy `ITCH_DESCRIPTION.md`, art in `assets/`, ship logic in `tools/ship.sh`. Provenance of every shipped asset is in `PROVENANCE.md`; the shipped notice is `odin/NOTICES.txt`.
