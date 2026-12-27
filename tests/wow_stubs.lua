-- wow_stubs.lua: LibGlass's part of the WoW: Forever mock for Lua 5.1 unit
-- tests. dofile("tests/wow_stubs.lua") FIRST in every test; drive it via the
-- WoW table.
--
-- The mechanics are WowTestKit's core (tests/kit.lua loads it at the commit
-- and build tests/kit.pin names; its README is the reference): strict
-- globals, secrets (WoW.Secret, issecretvalue), CreateFrame and the widget
-- method recorder (WoW.methodsCalled, checked by Kit.checkMethods), events
-- checked against the build, OnShow / OnHide, OnUpdate ticks, timers,
-- hooksecurefunc, print, combat lockdown. This file adds only what the
-- library, its probe and its tests use beyond them.
dofile("tests/kit.lua")
local Methods = WoW.Methods

--------------------------------------------------------------------------------
-- The tests' own helpers
--------------------------------------------------------------------------------

function WoW.IsSecret(v) return issecretvalue(v) end

-- A fresh client: no LibStub, so the next load starts the library from scratch.
function WoW.resetLibStub()
    rawset(_G, "LibStub", nil)
end

--------------------------------------------------------------------------------
-- Widget methods that differ from the core's, each because a test relies on it
--------------------------------------------------------------------------------

-- w._alpha records every SetAlpha the library asked for, on a gradient
-- texture too, and SetGradient keeps it: the tests read it as that record
-- ("the wash's region alpha left alone", "A: SetAlpha before its gradient",
-- the alphas an upgrade gives back). What the client draws is modelled where
-- it reads back: GetAlpha reads 1 on a gradient texture (measured on 70374,
-- #47, #53). The core models it in _alpha itself instead (SetAlpha ignored on
-- a gradient, SetGradient drops it), which those checks can't read.
function Methods.SetAlpha(w, a) w._alpha = a end
function Methods.GetAlpha(w) if w._gradient then return 1 end return w._alpha or 1 end
local coreSetGradient = Methods.SetGradient
function Methods.SetGradient(t, ...)
    local asked = t._alpha
    coreSetGradient(t, ...)
    t._alpha = asked
end

--------------------------------------------------------------------------------
-- Widget methods beyond the core's, each read by a test
--------------------------------------------------------------------------------

function Methods.SetTexCoord(t, ...) t._texCoord = { ... } end
function Methods.SetClipsChildren(w, v) w._clips = v end
function Methods.SetTextureSliceMargins(t, l, tp, r, b) t._slice = { l, tp, r, b } end

-- StatusBar: takes values (secret or not) without inspecting them, and keeps
-- the interpolation each call asked for (test_material's easing checks).
function Methods.SetMinMaxValues(b, lo, hi, interp) b._min, b._max, b._minMaxInterp = lo, hi, interp end
function Methods.GetMinMaxValues(b) return b._min, b._max end
local coreSetValue = Methods.SetValue
function Methods.SetValue(b, v, interp)
    coreSetValue(b, v)
    b._interp = interp
end

-- Button: its highlight texture (Glass.Pill softens it).
function Methods.SetHighlightTexture(b, file, blend)
    b._highlight = b._highlight or WoW.newWidget("Texture", b)
    b._highlight._file, b._highlight._blend = file, blend
end
function Methods.GetHighlightTexture(b) return b._highlight end

-- HookScript keeps each hook in w._hooks[script], and never runs it: the
-- track-length test (test_material) counts the bar's OnSizeChanged hooks
-- ("never hooked twice") and calls the one it finds, and the stub has no
-- OnSizeChanged to fire. The core's chains the hook into the script.
function Methods.HookScript(w, name, fn)
    w._hooks = w._hooks or {}
    w._hooks[name] = w._hooks[name] or {}
    table.insert(w._hooks[name], fn)
end

--------------------------------------------------------------------------------
-- Globals (each in the API dump)
--------------------------------------------------------------------------------

Enum = {
    UITextureSliceMode = { Stretched = 0, Tiled = 1 },
}
function CreateColor(r, g, b, a) return { r = r, g = g, b = b, a = a } end

-- Strict globals, last: any read of an undefined global is an error, except
-- the globals that are legitimately nil before first assignment: LibStub (the
-- bundled file checks for an earlier copy), GlassUF (the frozen v3 file) and
-- LibGlassProbeDB (the probe's SavedVariables, nil on a first load).
Kit.strict({ LibStub = true, GlassUF = true, LibGlassProbeDB = true })
