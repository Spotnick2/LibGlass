-- Rim.lua: a rim colour without an alpha (#78), on LibGlassProbe's helpers
-- (NS, from LibGlassProbe.lua).
--
-- r14: SetSurfaceRim(g, r, g, b) is documented to keep the rim's alpha, but up
--   to r13 it passed SetVertexColor an alpha of 1, which the client takes as
--   the texture's own alpha (WowTestKit#153): the rim went fully opaque. Four
--   controls of one instance on a black strip, its rims at 0.35 so an opaque
--   one stands out: untouched; white with no alpha (must look untouched);
--   white at alpha 1 (what r13 drew); red with no alpha.
--                                            /fp steps lg r14 walks it

local _, NS = ...
local Probe, say, label, board, report, minor, winner =
    NS.Probe, NS.say, NS.label, NS.board, NS.report, NS.minor, NS.winner

local RIM = 0.35
local SPECS = {
    { name = "1 untouched" },
    { name = "2 white, no alpha", colour = { 1, 1, 1 } },
    { name = "3 white, alpha 1", colour = { 1, 1, 1 }, alpha = 1 },
    { name = "4 red, no alpha", colour = { 1, 0.25, 0.2 } },
}

local RB = { controls = {} }

-- Each rim's alpha as the client reads it, against the one it should have.
local function rimState()
    local ok, parts = #RB.controls > 0, {}
    for _, c in ipairs(RB.controls) do
        local got = c.g.rim:GetAlpha()
        if math.abs(got - c.want) > 0.01 then ok = false end
        parts[#parts + 1] = string.format("%s: %.3f (want %.3f)", c.name, got, c.want)
    end
    local line = table.concat(parts, "; ")
    say("r14: " .. line)
    return ok, line
end

local function buildRims()
    if RB.root then RB.root:Hide() end
    local glass = LibStub("LibGlass-1.0"):New({ style = { rimAlpha = RIM } })
    RB.glass, RB.controls = glass, {}
    RB.root = board(glass, 940, 190, "LibGlass #78: a rim colour without an alpha",
        "One instance, rims at 0.35. Only the third asks for alpha 1. /fp steps lg r14 walks it")
    local strip = RB.root:CreateTexture(nil, "BACKGROUND")
    strip:SetPoint("TOPLEFT", RB.root, "TOPLEFT", 0, -70)
    strip:SetPoint("BOTTOMRIGHT", RB.root, "BOTTOMRIGHT")
    strip:SetColorTexture(0, 0, 0, 0.9)
    for i, spec in ipairs(SPECS) do
        local host = CreateFrame("Button", nil, RB.root)
        host:SetSize(205, 60)
        host:SetPoint("TOPLEFT", RB.root, "TOPLEFT", 24 + (i - 1) * 229, -100)
        local g = glass.Apply(host, "large")
        local c = spec.colour
        if c then glass.SetSurfaceRim(g, c[1], c[2], c[3], spec.alpha) end
        label(glass, g.top, spec.name, 13, 16, -22)
        RB.controls[i] = { name = spec.name, g = g, want = spec.alpha or RIM }
    end
    RB.root:Show()
    return rimState()
end

local function needRims() if not RB.root then buildRims() end; RB.root:Show() end

-- 1, 2 and 4 disabled, then 2 and 4 coloured again: they must stay dimmed.
local function setDisabled(off)
    needRims()
    local glass = RB.glass
    for i, c in ipairs(RB.controls) do
        if i ~= 3 then
            glass.SetSurfaceEnabled(c.g, not off)
            local colour = SPECS[i].colour
            if off and colour then glass.SetSurfaceRim(c.g, colour[1], colour[2], colour[3]) end
            c.want = off and RIM * glass.STYLE.disabledAlpha or RIM
        end
    end
    return rimState()
end

Probe:Command("r14", function() buildRims() end, "#78: rims coloured without an alpha")
NS.hides[#NS.hides + 1] = function() if RB.root then RB.root:Hide() end end

Probe:Steps("r14", {
    title = "LibGlass #78: a rim colour keeps the alpha",
    rev = 1,
    { text = "Checking which copy of LibGlass is running: r14 or later, and this probe's own.",
      auto = true, run = report,
      check = function()
          local m, host = minor(), winner()
          return type(m) == "number" and m >= 14 and host == "LibGlassProbe", "LibGlass r" .. tostring(m) .. " from " .. host
      end },
    { text = "Open the board: four controls on a black strip. Drag it by its header so this panel doesn't cover them.",
      button = "Show board", run = buildRims, check = rimState, screenshot = "r14: the rims" },
    { text = "Do controls 1 and 2 have the same faint rim, and control 3 a clearly brighter one?", ask = true },
    { text = "Is control 4's rim red and faint, not at full strength like control 3's?", ask = true },
    { text = "Disable 1, 2 and 4, and colour 2 and 4 again while they're disabled.", button = "Disable",
      run = function() return setDisabled(true) end, check = rimState, screenshot = "r14: disabled" },
    { text = "Are the rims of 1, 2 and 4 all fainter than before, with 1 and 2 still alike?", ask = true },
    { text = "Enable them again.", button = "Enable", run = function() return setDisabled(false) end, check = rimState },
    { text = "That's all. Press Finish, then type /reload so the results and screenshots are saved." },
})

NS._test = NS._test or {}
NS._test.Rim = { RB = RB }
