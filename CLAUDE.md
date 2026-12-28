# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

LibGlass-1.0 is the **"liquid glass" material for World of Warcraft: Forever 1.60.1** (Interface
`16001`) addons, written in **Lua 5.1**, as an **embedded LibStub library**. Single owner
(Spotnick). It replaces the hand-copied `Glass.lua` that lived in eight addons: GlassUnitFrames
(the original), GlassChat, Gnomesweeper, GlassRaidFrames, GlassPanel, GlassMiniMapBar,
AltStable and LibGroupBuffs.

Players never install it: each addon embeds a copy under `Libs\LibGlass-1.0\` through `.pkgmeta`
externals, and LibStub runs the newest copy loaded.

**Status (2026-12-28): `r14` released** (tag on `81f7863`, #78/#79; every tag from r1 has a GitHub
Release, #30). A fix: `SetSurfaceRim` with a colour and no alpha keeps the rim's alpha (r9 to r13 made
the rim opaque). Checked on 71619 with `/fp steps lg r14`. No consumer change is needed; pins move to
r14 on their next release.

`r13` is `5b2c9ab` (#46/#73). It adds `Glass.Button`, Glass Action Bars' button skin moved into the library
(`docs/GLASS-MATERIAL.md` section 8, the contract below), and 7 `button_*` textures. Checked on
70959 with `/fp steps lg button`. Glass Action Bars migrates onto it next (with a look parity
check), then Apotheca#41 pins r13; other consumers move their pins on their next release.

`r12` is `34a2dd5` (#69). `FONTS[key].file` follows the client's locale: the Cyrillic Friz on ruRU, the
Korean and Chinese fonts on koKR/zhCN/zhTW, r11's files elsewhere. `GetLocale` is read through
`rawget`, so strict test stubs without it keep r11's files. Checked on 70938 (enUS) with
`/fp steps lg fonts`. No consumer change was needed.

`r11` is `43fd134` (#64). It adds:
- `New({ preset = "pearl" })`, the Glass suite's theme: clean with wash 0.10, gloss 0.15, frost 0.06
  and rim 0.6, chosen in game one layer at a time;
- `"classic"` as a preset name, and `inst.preset`;
- a fix: `OnBarColor` paints the fill back on every `SetStatusBarColor`. The client's call replaces the
  fill's gradient, so bars recoloured on every event drew opaque.

Checked on 70450 with `/fp steps lg repaint`, `pearl` and `r11`. Consumers:
- Glass UI offers Pearl (GlassUI#24, `docs/SUITE.md`);
- GlassUnitFrames#129 and GlassRaidFrames#67 follow it and pin r11;
- GlassUnitFrames' old "same colour isn't repainted" assertion is updated there.

`r10` is `979a1b8` (`SetTrackLength` and `STYLE.trackLength`, the track ramp at the fill's moving
edge, #60). `r9` is `fcfd472` (`SetSurfaceRim` and `SetSurfaceAlpha`, one surface's own rim colour
and region alphas, #40; `Reflect`, the reflective shell's layers, #56). `r8` is `7b1b1e6`
(the bar fill's opacity is drawn in its gradient, #53). `r7` is
`7d0dca4` (the disabled look dims the wash and edge glow through their gradients, and `SetWash`,
#47). `r6` is `9a23930` (the opt-in
clean preset and independent body opacity, #41). `r5` is `efa8b40`
(`Glass.Pill`, #31). `r4` is `330ef47` (the disabled look's default 0.4 → 0.25, #24).
`r3` is `87b3c04` (per-surface tint, disabled look and thin rims, for Time Is Money; checked in
game 2026-10-07). `r2` is `ed57e53` (`Glass.Disc`, for PortalRoulette, which pins `tag: r2`);
`r1` is `562da7b`. GlassUnitFrames is the pilot consumer (Phase 2 done, pinned to `tag: r1`).
Phase 3, the other Glass addons, is tracked in #3, with the per-addon guide at
`C:\Projects\WoW\References\Docs\LIBGLASS-MIGRATION.md`. Phase 4 (#4) is the embedded-libraries guide.
`docs/PLAN.md` is the approved plan (adversarially reviewed by Codex, findings reconciled in it).

Work goes through GitHub issues and PRs at `github.com/Spotnick2/LibGlass` (**public**: the
packager clones externals anonymously, so it must stay public). License: MIT.

## Layout (target, per `docs/PLAN.md`)

- **No TOC.** Entry point `LibGlass-1.0.xml`: `LibStub\LibStub.lua`, then `LibGlass.lua`.
- **`LibGlass.lua`**: the one runtime file. `MAJOR, MINOR = "LibGlass-1.0", N`.
- **`Media\`**: exactly the 34 textures the code names (r1: `bar_edge bar_fill bar_mask body_mask
  body_mask_small gloss grain rim5 rim5_small rim_dark5 rim_dark5_small shadow shadow_small
  sheen2 track_fade`; r2: `disc_mask disc_rim disc_rim_dark disc_shadow` and their `_small`
  versions; r3: `rim_thin rim_dark_thin` and their `_small` versions; r13: `button_rim button_halo
  button_ripple button_mask button_gloss button_socket_rim button_socket_shade`, byte-identical to
  GlassActionBars' at `eb3afd3`). Generated, never hand-edited.
- **`Tools\make_textures.py`**: the texture generator (Pillow + numpy).
  **`Tools\deploy.ps1`**: the helper consumers call to copy this checkout into
  `AddOns\<Addon>\Libs\LibGlass-1.0` (preflight: XML, Lua, all textures, LICENSE).
- **`Tools\LibGlassProbe\`**: the developer probe, a ForeverProbe module (`/fp lg`; read
  `C:\Projects\WoW\References\Docs\PROBES.md` before changing it). It embeds this checkout. It holds
  the r6 track comparison and the r7 disabled-look check (`/fp steps lg r7`); `Pearl.lua` holds the
  #64 procedures (`/fp steps lg repaint`, `/fp steps lg pearl`); `Buttons.lua` the r13 button
  skin's (`/fp steps lg button`, #46); `Rim.lua` the r14 rim check (`/fp steps lg r14`, #78). Never packaged.
- **`docs\GLASS-MATERIAL.md`**: the material write-up (moved here from GlassUnitFrames). **Any
  change to `LibGlass.lua`, `Tools/make_textures.py` or the material parameters updates it in
  the same commit.**
- **`tests\`**: see Testing.

## The contract (read before changing anything)

Consumers depend on more than the functions. Within `LibGlass-1.0`, **the API only grows**:
never remove, rename or change the meaning of any of these. A breaking change is `LibGlass-2.0`,
side by side.

- **`LibGlass:New(opts?)`** returns a per-addon **instance**. Opts: `style` (overrides of
  `STYLE`), `font` (a `FONTS` key), and from r6 `preset` and `bodyAlpha` (a plain number in 0..1).
  - Presets: `"clean"` (r6), then `"classic"` and `"pearl"` (r11). Anything else errors. `"classic"` is the
    defaults alone, exactly `New()`. Pearl is clean with wash 0.10, gloss 0.15, frost 0.06 and
    rimAlpha 0.6.
  - Precedence: defaults, preset, `style`, then `bodyAlpha`.
  - From r11 the instance records `inst.preset`: the name asked for, `"classic"` without one. It is nil
    on an instance an older copy made, and an upgrade never sets it.
  r6 `STYLE` keys: `thinRim` (Apply and Inset map large/small to thin/thin_small), `shadowAlpha`
  (body shadow, default 1) and `bodyAlpha` (body opacity read at build time, over `tint[4]`;
  nil = the tint's alpha). Construction settings: built surfaces are never restyled.
- Instance functions, dot-called (`Glass.Apply(...)`, not `Glass:Apply`): `Apply(host,
  "large"|"small"|"thin"|"thin_small") → g` (thin sizes r3), `Disc(host, "disc"|"disc_small")
  → g` (r2; square host, `g.edge` nil), `Bar(parent, height)`, `Mask(host, file, margin,
  inset?, anchor?)` (`margin` nil = unsliced, r2), `Font(parent, size, justify?)`, `Sheen(g, host, w, h)`, `SetBar(bar, max, value, snap?)`,
  `Smooth()`, `Inset(size?)`, `ContentLevel(host)`, `SetFillAlpha`, `SetRimAlpha`,
  `SetTrackAlpha`, `SetFillEnd`, `SetEdgeAlpha`, `SetEdge(g, top, glow, bottom, glowh?)`,
  `SetFont(key)`, `SetSurfaceTint(g, r, g, b, a?)` and `SetSurfaceEnabled(g, enabled)` (r3,
  per surface; disabling scales each region's own alpha and enabling gives it back, via
  `glassBase`/`glassDim` on the region; `SetRimAlpha` keeps a disabled rim dimmed),
  `Pill(button, opts?) → pill, g` and `RelevelPill(pill)` (r5: the small glass button behind a
  symbol; `opts.size`/`side`/`highlight`; the surface is kept on the pill as `pill.glassPill`),
  `SetWash(g, top)` (r7: one surface's wash peak, 0 hides it). The wash and the edge's glow are
  gradients, which ignore `SetAlpha` (#47): their alpha lives in the gradient, from the peak kept
  on the region as `glassPeak`, and `SetSurfaceEnabled` dims them through it (r7).
  `SetSurfaceRim(g, r, g, b, a?)` and `SetSurfaceAlpha(g, "rim"|"dark"|"grain"|"shadow", a)` (r9,
  #40: one surface's rim colour as vertex RGB, and region alphas through `glassBase`, so they hold
  on a disabled surface; a rim given an alpha is marked `glassOwnAlpha` and `SetRimAlpha` skips it
  until `SetSurfaceRim(g)`). `Reflect(g, host, opts?) → rf` (r9, #56: the reflective shell's
  static gradient layers, `g.reflect = { rim, top, header }`, each with its gradient kept as
  `glassStops`; `SetSurfaceEnabled` dims them through it).
  `SetTrackLength(len)` (r10: 0 = the track ramp across the whole bar, the default; a fraction in
  0.01..1 = only its fade, from the fill's moving edge over that fraction of the bar's width,
  every bar of the instance, live; also the `STYLE.trackLength` construction key).
  The button skin (r13, #46, `docs/GLASS-MATERIAL.md` section 8): `Button(button, regions?, opts?)
  → skin` or `nil, "combat"|"skinned"` (setup, out of combat; regions by role `icon pushed
  highlight hotkey count name` and a `fade` map; opts `look(key)`, `tune(key)`, `onError(step,
  msg)`, `maskIcon`, `inset`), `ButtonSkin(button)`, `ButtonDefault(key)`, and the paint calls
  `SetButtonEmpty(skin, isEmpty)`, `RefreshButton(skin)`, `RefreshButtons()` (combat-safe),
  `RestyleButton(skin)` (setup again, never refused in combat) and `SetButtonShown(skin, shown)`
  (off lets go: owned alphas to 1, the caller restores its look). **Nothing is written on the
  button**; the look is read through the getters each time; each build step runs under its own
  pcall. The skin handle's fields are read-only: `button body g regions occupied small failures`.
  The hooks (`OnEnter OnLeave OnHide OnMouseDown`) call `lib.impl.ButtonHook(skin, what)` and the
  driver `lib.impl.ButtonStep(elapsed)`: keep both calling conventions and every skin field's
  meaning. `lib.buttons` (button → skin) is shared: the first instance to skin a button holds it.
- Instance data: `STYLE`, `EDGE`, `fontKey`, `TUNABLES` (own copies); `MEDIA`, `SIZES`, `FONTS`,
  `TRACK_LEVEL`, `OVERLAY_LEVEL`, and from r13 `BUTTON` (`TUNE_ORDER`, `LOOK`) (shared,
  read-only). From r12 (#69) `FONTS[key].file` is the
  client locale's file for that key (Cyrillic Friz on ruRU, the Korean and Chinese fonts on
  koKR/zhCN/zhTW, r11's Latin files elsewhere), chosen at load; GlassRaidFrames and GlassActionBars
  read `.file` directly.
- **Region fields consumers reach into:** `g.{size,shadow,mask,tint,grain,wash,top,dark,rim,edge}`
  (from r9, `g.reflect.{rim,top,header}`),
  `bar.{glassMask,track,trackClip,overlay,trackColor}`. From r6, `g.size` is the resolved
  texture-set key: clean instances map requested large/small to thin/thin_small;
  Sheen uses that resolved geometry. GlassChat, AltStable, Gnomesweeper and
  LibGroupBuffs retint, re-alpha or hide these directly.
- **Texture file names** in `Media\`: frames built earlier keep the old path. Add, never rename.
- AltStable mutates its instance's `STYLE` before each `Apply`. That must keep working.
- **Isolation:** an instance's setters touch only the surfaces built through that instance.

## Upgrade rules (several addons ship copies; the newest one wins, and it may not be yours)

These follow `C:\Projects\WoW\References\Docs\EMBEDDED-LIBRARIES.md` §5 (it replaced the porting guide's
"Sharing one library across your addons" section). Treat it as fact.

- **Dispatch at call time.** Instance functions, `TUNABLES[i].set` and **every hook installed on a
  frame** (`SetStatusBarColor`, `SetHeight`, `SetFrameLevel`) call `lib.impl.<name>(...)` when
  they run. Never capture `local impl = lib.impl` or a local implementation function in anything
  that outlives the load: an older copy's closure would run old code forever, and re-hooking
  would run both.
- **Reuse tables in place.** `lib.impl`, `lib.instances` and every public table keep their
  identity across upgrades (`X = X or {}`, fill in place). That includes `lib.FUNCTIONS`: from r2
  new names are appended to it (r1 replaced it wholesale).
- **Narrow migration.** A newer copy fills only *missing* `STYLE`/`EDGE` keys (`== nil`) on older
  instances and appends new `TUNABLES` entries. It never repaints existing regions and never
  rebuilds geometry (consumer overrides must survive; protected frames can't be touched in
  combat). Setters skip regions older code didn't build.
- **Stated limitation:** a builder change doesn't retrofit frames that were already built.
- **Completion marker:** `lib.ready = MINOR` on the **last line** of `LibGlass.lua`; `New` fails
  loudly when `lib.ready` isn't the active MINOR.
- `lib.MEDIA` is the winning copy's folder (`Interface\AddOns\<host>\Libs\LibGlass-1.0\Media\`,
  from the `...` addon name); instances resolve `MEDIA` through it at call time.

## Releasing

- **Raise `MINOR` for every behaviour change**, in the same PR. Tag the merge commit `r<MINOR>`
  (`git tag r2 && git push origin r2`). Never move or reuse a tag.
- **After pushing tag `rN`, in order** (`EMBEDDED-LIBRARIES.md` §9):
  1. **A GitHub Release** (#30): `gh release create rN --verify-tag --title "rN: <what it adds>"
     --notes-file <notes>`. `--verify-tag` aborts if the tag isn't on the remote; without it gh
     creates the tag on `main`'s HEAD, which may not be the merge commit. The notes are written by
     hand, not `--generate-notes` (PR titles don't say what a consumer must do): what changed (API
     added, defaults changed, new `Media\` files), **what a consumer must do** (bump the pin, or
     nothing; any `.pkgmeta` ignore change), and what the in-game check showed. (r4 was tagged
     before its check, against the rule below; its release says so.)
  2. **Freeze the fixture** (see Testing), in its own PR.
- **Consumers pin a tag** in `.pkgmeta` (`tag: rN`), not `tag: latest` (the packager picks the
  newest tag by creation date and falls back to branch HEAD). A consumer bumps its pin **only when
  it releases anyway**. Players still get fixes early: the newest copy loaded wins.
- **The library is never packaged on its own**: the packager stops without a TOC. What a consumer's
  zip holds under `Libs/LibGlass-1.0/` is asserted in **GlassUnitFrames' CI** (the pilot).
- Consumers must repeat this repo's non-dot ignores under `Libs/LibGlass-1.0/` in their own
  `.pkgmeta`: **CurseForge's packager does not honour an external's own ignore list** (measured in
  Priestly's published zip, Priestly #53).
- **Before tagging:** run the pilot consumer's tests against this checkout
  (`$env:LIBGLASS`, `pwsh ..\GlassUnitFrames\tests\run.ps1`), and validate in game: the
  owner's run of the probe (`Tools\LibGlassProbe`) is enough, and its results are read from the
  SavedVariables files, not pasted.
- No CHANGELOG file for the library (LibGroupBuffs precedent): the **GitHub Releases are its
  history**, and consumers read them before bumping a pin. The consumers' changelogs carry
  player-facing notes.

## Testing

Plain Lua 5.1 scripts, no dependencies besides the scaffolding below.

The test scaffolding is WowTestKit (`C:\Projects\WoW\WowTestKit`; its README is the reference)
at the commit and client build `tests\kit.pin` names. `tests\run.ps1` puts that commit in
`%LOCALAPPDATA%\WowTestKit\<sha>` and hands off to the kit's runner; CI fetches it with
`tests\fetch_kit.sh`. `tests\kit.lua`, `kit.ps1` and `fetch_kit.sh` are the kit's bootstrap
copies: never edit them here. A kit need is an issue on the kit, worked around in
`tests\wow_stubs.lua` with a `-- WowTestKit #N:` comment meanwhile. `tests\run.ps1 -KitDev`
runs against the `..\WowTestKit` working copy instead of the pin.

- `tests\wow_stubs.lua` adds what the library and its probe use beyond the kit's core (strict
  globals, `newproxy` secrets, the widget method recorder, `hooksecurefunc`...). It keeps `_alpha`
  as the record of every `SetAlpha` asked for (`GetAlpha` reads 1 on a gradient), and `HookScript`
  kept in `w._hooks`. The per-widget call log the parity and no-repaint checks read (`WoW.widgets`,
  each one's `w._log`) is the kit's.
- `tests\harness.lua` loads the library **through the XML's order** (`xmlScripts`, `copyOf`,
  `loadCopy`), and the probe through its TOC. LibGlass has no TOC of its own, so there's no
  `test_toc`: a file the XML lists that doesn't exist fails every test's load.
- `test_methods.lua` checks every widget method the library calls with `Kit.checkMethods`, against
  the pinned build; `test_probe.lua` does the same for the probe and its host.
- `tests\run.ps1` runs `luac -p` on the XML's files, the tests and the probe, then every
  `tests\test_*.lua`.

- **Look parity:** `tests/test_parity.lua` builds the same surfaces with the frozen
  `tests/fixtures/GlassUF-v3.lua` (GUF @ `09b6f0d`) and with the library, and compares every widget
  call. A deliberate look change says so in its PR and adjusts that test (and `docs/GLASS-MATERIAL.md`).
- Must cover: instance isolation; the upgrade path (r1: a synthetic newer copy loaded over the
  current one; from r2: every frozen release `tests\fixtures\LibGlass-rN.lua`, listed in
  `tests/harness.lua`'s shared `RELEASES`), including hooks after an upgrade and an older copy loading
  second being a no-op. The fixture of the current MINOR must equal `LibGlass.lua`, so a code change
  after a release fails until MINOR is raised. Only the Lua is compared: a `Media\`, XML or
  LibStub change after a release needs the same bump, by hand. After pushing tag `rN`, freeze
  `git show rN:LibGlass.lua` as its fixture and add it to `RELEASES`; `MEDIA` following the winning
  host; the `lib.ready` check; `Media\` holding exactly the textures the code names.
- **Mutation-test new tests**: break the behaviour (capture `local impl` in a hook, share a
  registry) and confirm they go red.
- The stub must model the client's absences: fail on any unstubbed global; confirm a global
  exists in the dump before stubbing it.

## Toolchain and commands

```powershell
& 'C:\Program Files (x86)\Lua\5.1\luac.exe' -p LibGlass.lua         # syntax check; silent on success
pwsh tests\run.ps1                                                   # luac -p + every tests\test_*.lua
python Tools\make_textures.py                                        # regenerate Media\*.tga
pwsh Tools\LibGlassProbe\deploy.ps1                                  # ForeverProbe + this checkout + the probe, into AddOns
```

Use the Lua 5.1 toolchain at `C:\Program Files (x86)\Lua\5.1\`, not a newer Lua on `PATH`.

## References

- `C:\Projects\WoW\References\Docs\EMBEDDED-LIBRARIES.md`: the embedded-library guide (Phase 4), written
  from what this library and LibGroupBuffs measured. Packaging, pinning, upgrade rules and tests
  that apply beyond LibGlass go there.
- `C:\Projects\WoW\References\Docs\PORTING-TBC-TO-FOREVER.md`: measured client facts. Other sessions edit
  both files, so re-read before editing, and keep your edits to the section you mean to change.
- `C:\Projects\WoW\References\Forever\api\forever-api-1.60.1.70338.md`: the API dump (widget methods included).
  Presence is not a contract.
- `C:\Projects\WoW\LibGroupBuffs`: the precedent embedded library (multi-file MINOR guards, fixtures,
  `test_versions.lua`). Consumed by Priestly, Magely, Wildly.
- `C:\Projects\WoW\GlassUnitFrames`: the original `Glass.lua` (v3, with the directional edge) and the
  pilot consumer.

Forever facts that matter here: textures are uncompressed 32-bit TGA, power-of-two; a **new
texture file loads after `/reload`**, only a brand-new addon folder needs a client restart;
`SetGradient` takes colour objects; sliced masks fail on boxes small in both directions (see
`docs/GLASS-MATERIAL.md` §6). Bars take secret values straight into `SetMinMaxValues`/`SetValue`;
the library must never do arithmetic, comparison, truth tests or string work on a value a consumer
passes in, with one exception. **Colours passed to a glass bar's `SetStatusBarColor` must be
plain**: its hook compares RGB and alpha with the last colour (`==`), defaults the alpha
(`a or 1`) and multiplies the alpha by `fillEnd` (v3 behaviour, kept for parity). Comparing or
truth-testing a secret throws (porting guide §4, measured), so a secret colour would throw there.
Supporting secret colours would mean reworking all three, not just the comparison. The tuning
and per-surface setters (`SetRimAlpha`…, `SetSurfaceTint`, `SetSurfaceEnabled`, `SetWash`,
`SetSurfaceRim`, `SetSurfaceAlpha`) and `Reflect`'s options range-check or truth-test their
arguments, so they take plain values too: secrets belong in bar values only.

## Workflow (sibling conventions)

- Issue → branch off `main` → PR with `Closes #N` → review (owner-launched) → squash-merge (by the
  owner). Never commit to `main` (the bootstrap commit was the one exception: a new repo has no
  `main` to branch from). Commit or push only when asked. Before committing, `luac -p` must be
  clean and the tests green.
- **The owner merges and closes PRs, and launches reviews.** Claude opens the issue, branch and
  PR, runs the tests, and stops there: never `gh pr merge` or close a PR, and never start a Codex
  or Fable review on its own. When the owner posts or points to a review, reconcile it and push
  the fixes to the PR.
- Review policy: use the shared `$wow-addon-review` skill for PR reviews. Adversarial review
  (launched by the owner) runs through `/codex-consult`; always hand it this file and the porting
  guide. Verify its claims before acting; push back when it adds complexity to a single-owner
  library.
- Consumers are separate repos with their own sessions; change them only through their own PRs.

## Conventions

- **Right-size for a single maintainer.** Simplest thing that works; no speculative config.
- **Measured beats reasoned.** If a claim about the client can be checked in game, check it.
- Keep a `_test` seam table at the bottom of `LibGlass.lua` for test-only internals; don't
  promote internals to globals.

## Consulting Codex

The shared `codex-consult` skill (user level) has the invocation and the gotchas. For this repo:

For LibGlass, good things to hand Codex:
- anything that changes the upgrade path: `lib.impl` dispatch, hooks installed on frames,
  migration of older instances, the completion marker (a newer copy must run on frames an older
  copy built, and an older copy loading second must do nothing);
- anything that could break the additive-API contract (a removed or renamed function, field,
  region field, `TUNABLES` key or texture name);
- the `SetStatusBarColor` hook path, which can see secret-adjacent values from consumers;
- the render-cost budget of the glass layers (texture count, `OnUpdate` / animation use);
- packaging: `.pkgmeta`, what a consumer's zip ends up holding under `Libs/LibGlass-1.0/`.

**Always hand it `CLAUDE.md` alongside the diff or plan**, plus
`C:/Projects/WoW/References/Docs/PORTING-TBC-TO-FOREVER.md` and any `docs/` probe results. Those findings
were measured on the live client. Without them, a cold reviewer argues from Classic-era or Retail
behaviour that doesn't hold here: that auras throw for the whole group in combat, that secure
snippets and state drivers are broken, that some unit numbers are secret.
`C:/Projects/WoW/References/Forever/api/forever-api-<version>.<build>.md` (take the highest build) is the full API surface when a question
turns on whether something exists. The precedent embedded library is `C:/Projects/WoW/LibGroupBuffs`
(consumed by `C:/Projects/WoW/Priestly`), and the pilot consumer is `C:/Projects/WoW/GlassUnitFrames`.
