-- Core.lua
-- AthGuild namespace, config, and fallback theme.

AthGuild = {}
local A = AthGuild

A.VERSION    = "1.1.0"
A.ADDON_NAME = "AthGuild"

-- ── Fallback theme (used when AthCore is not loaded) ──────────────────────────
A.T = {
    bg         = { r=0.08, g=0.08, b=0.09, a=0.97 },
    bgPanel    = { r=0.10, g=0.10, b=0.11, a=0.95 },
    bgHeader   = { r=0.12, g=0.12, b=0.13, a=1.00 },
    bgInput    = { r=0.06, g=0.06, b=0.07, a=1.00 },
    bgRow      = { r=0.11, g=0.11, b=0.12, a=0.90 },
    border     = { r=0.76, g=0.60, b=0.13, a=1.00 },
    borderDim  = { r=0.50, g=0.40, b=0.10, a=0.60 },
    accent     = { r=1.00, g=0.82, b=0.00, a=1.00 },
    accentDim  = { r=0.70, g=0.57, b=0.00, a=1.00 },
    gold       = { r=1.00, g=0.82, b=0.00, a=1.00 },
    green      = { r=0.20, g=0.95, b=0.40, a=1.00 },
    red        = { r=1.00, g=0.30, b=0.30, a=1.00 },
    teal       = { r=0.20, g=0.85, b=0.85, a=1.00 },
    textPri    = { r=0.95, g=0.95, b=0.95, a=1.00 },
    textMuted  = { r=0.55, g=0.55, b=0.55, a=1.00 },
    rowEven    = { r=0.10, g=0.10, b=0.11, a=0.92 },
    rowOdd     = { r=0.08, g=0.08, b=0.09, a=0.92 },
    rowHover   = { r=0.18, g=0.16, b=0.10, a=0.85 },
    tabActive  = { r=1.00, g=0.82, b=0.00, a=0.18 },
    tabInact   = { r=0.00, g=0.00, b=0.00, a=0.00 },
}

-- ── Resolve shared references ─────────────────────────────────────────────────
-- Use AthCore if available, otherwise fallback to embedded helpers.

function A.GetTheme()
    if _G["AthCore"] and AthCore.T then return AthCore.T end
    return A.T
end

function A.GetShared()
    if _G["AthCore"] and AthCore.Shared then return AthCore.Shared end
    return nil -- modules must guard against nil
end

function A.GetUtils()
    if _G["AthCore"] and AthCore.Utils then return AthCore.Utils end
    return nil
end

-- ── Config defaults ───────────────────────────────────────────────────────────

local GLOBAL_DEFAULTS = {
    leaderboard    = {},   -- name -> { score, highKey, totalRuns, ts }
    window = {
        point    = "CENTER",
        relPoint = "CENTER",
        xOfs     = 0,
        yOfs     = 0,
        width    = 890,
        height   = 695,
    },
}

local CHAR_DEFAULTS = {
    -- no sub-tabs; single combined view
}

local function ApplyDefaults(target, defaults)
    for k, v in pairs(defaults) do
        if target[k] == nil then
            if type(v) == "table" then
                target[k] = {}
                ApplyDefaults(target[k], v)
            else
                target[k] = v
            end
        elseif type(v) == "table" and type(target[k]) == "table" then
            ApplyDefaults(target[k], v)
        end
    end
end

function A.ConfigInit()
    if not AthGuildDB then AthGuildDB = {} end
    if not AthGuildCharDB then AthGuildCharDB = {} end
    ApplyDefaults(AthGuildDB, GLOBAL_DEFAULTS)
    ApplyDefaults(AthGuildCharDB, CHAR_DEFAULTS)
    A.DB     = AthGuildDB
    A.CharDB = AthGuildCharDB
end
