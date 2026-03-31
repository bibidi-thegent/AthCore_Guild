-- UI/Leaderboard.lua
-- M+ Rating leaderboard charts (Rating, Highest Key, Total Runs).
-- Displayed in the right portion of the Guild window.

local A = AthGuild
A.Leaderboard = {}
local LB = A.Leaderboard

local panel       = nil
local boardFrames = {}
local rowPool     = {}
local lastUpdFS   = nil
local refreshBtn  = nil
local gkeysBtn    = nil

local BOARD_DEFS = {
    { key = "score",     label = "M+ Rating",   field = "score",     suffix = ""  },
    { key = "highKey",   label = "Highest Key",  field = "highKey",   suffix = "+" },
    { key = "totalRuns", label = "Total Runs",   field = "totalRuns", suffix = ""  },
}

local ROW_COUNT  = 10
local BOARD_W    = 195
local BOARD_H    = 280
local ROW_H      = 24
local HEADER_H   = 28
local BOARD_PAD  = 8
local MEDAL_HEX  = { "FFD700", "C0C0C0", "CD7F32" }

local function T() return A.GetTheme() end
local function S() return A.GetShared() end
local function U() return A.GetUtils() end

-- ── Board builder ────────────────────────────────────────────────────────────

local function MakeBoard(parent, boardDef, xOfs)
    local t = T()
    local s = S()

    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    f:SetSize(BOARD_W, BOARD_H)
    f:SetPoint("TOPLEFT", parent, "TOPLEFT", xOfs, -24)
    s.SetBackdrop(f, t.bgPanel, t.border)

    local hdr = CreateFrame("Frame", nil, f, "BackdropTemplate")
    hdr:SetPoint("TOPLEFT",  f, 0, 0)
    hdr:SetPoint("TOPRIGHT", f, 0, 0)
    hdr:SetHeight(HEADER_H)
    s.SetBackdrop(hdr, t.bgHeader, nil)

    local titleFS = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleFS:SetPoint("CENTER")
    titleFS:SetTextColor(t.accent.r, t.accent.g, t.accent.b)
    titleFS:SetText(boardDef.label)

    local line = hdr:CreateTexture(nil, "OVERLAY")
    line:SetHeight(2)
    line:SetPoint("BOTTOMLEFT",  hdr)
    line:SetPoint("BOTTOMRIGHT", hdr)
    line:SetColorTexture(t.border.r, t.border.g, t.border.b)

    local rows = {}
    for i = 1, ROW_COUNT do
        local rowY = -(HEADER_H + 3 + (i - 1) * ROW_H)
        local row = CreateFrame("Frame", nil, f, "BackdropTemplate")
        row:SetPoint("TOPLEFT",  f, 2, rowY)
        row:SetPoint("TOPRIGHT", f, -2, rowY)
        row:SetHeight(ROW_H)
        s.SetBackdrop(row, (i % 2 == 0) and t.rowEven or t.rowOdd, nil)

        local rankFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        rankFS:SetPoint("LEFT", 6, 0); rankFS:SetWidth(24); rankFS:SetJustifyH("LEFT")

        local nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        nameFS:SetPoint("LEFT", 30, 0); nameFS:SetPoint("RIGHT", row, "RIGHT", -44, 0)
        nameFS:SetJustifyH("LEFT"); nameFS:SetWordWrap(false)

        local valFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        valFS:SetPoint("RIGHT", -4, 0); valFS:SetWidth(40); valFS:SetJustifyH("RIGHT")

        rows[i] = { frame = row, rankFS = rankFS, nameFS = nameFS, valFS = valFS }
    end

    return f, rows
end

-- ── Refresh ──────────────────────────────────────────────────────────────────

function LB.Refresh()
    if not panel then return end

    local t = T()
    local u = U()
    local db = A.DB and A.DB.leaderboard or {}
    local myName = (AthCore and AthCore._playerName) or UnitName("player") or ""

    for bi, def in ipairs(BOARD_DEFS) do
        local field  = def.field
        local suffix = def.suffix

        local entries = {}
        for name, data in pairs(db) do
            local val = tonumber(data[field]) or 0
            table.insert(entries, { name = name, val = val })
        end
        table.sort(entries, function(a, b) return a.val > b.val end)

        local pool = rowPool[bi]
        for i = 1, ROW_COUNT do
            local r   = pool[i]
            local ent = entries[i]

            if ent then
                local rankHex = MEDAL_HEX[i]
                if rankHex then
                    r.rankFS:SetText(u.Colorize(rankHex, "#" .. i))
                else
                    r.rankFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
                    r.rankFS:SetText("#" .. i)
                end

                local shortName = u.ShortName(ent.name)
                if shortName == myName then
                    r.nameFS:SetTextColor(t.accent.r, t.accent.g, t.accent.b)
                else
                    r.nameFS:SetTextColor(t.textPri.r, t.textPri.g, t.textPri.b)
                end
                r.nameFS:SetText(shortName)
                r.valFS:SetText(u.FormatNumber(ent.val) .. suffix)
                r.valFS:SetTextColor(t.gold.r, t.gold.g, t.gold.b)
                r.frame:Show()
            else
                r.rankFS:SetText("|cff444466#" .. i .. "|r")
                r.nameFS:SetText("|cff444466--|r")
                r.valFS:SetText("")
                r.frame:Show()
            end
        end
    end

    -- Last updated
    local latest = 0
    for _, data in pairs(db) do
        local ts = tonumber(data.ts) or 0
        if ts > latest then latest = ts end
    end
    if latest > 0 then
        lastUpdFS:SetText("Last updated: " .. date("%Y-%m-%d %H:%M", latest))
    else
        lastUpdFS:SetText("Last updated: --")
    end

    -- Refresh personal stats
    if A.MyMPlus and A.MyMPlus.Refresh then
        A.MyMPlus.Refresh()
    end
end

-- ── Build ────────────────────────────────────────────────────────────────────

function LB.Build(parent)
    if panel then return panel end

    local t = T()
    local s = S()

    panel = CreateFrame("Frame", nil, parent)
    panel:SetAllPoints(parent)

    -- Note
    local noteFS = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    noteFS:SetPoint("TOPLEFT", panel, 8, -4)
    noteFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
    noteFS:SetText("Scores update when guild members log in or click Refresh.")

    -- Boards - center them in the available width
    local totalW = #BOARD_DEFS * BOARD_W + (#BOARD_DEFS - 1) * BOARD_PAD
    local availW = parent:GetWidth()
    local startX = math.floor((availW - totalW) / 2)
    if startX < 4 then startX = 4 end

    boardFrames = {}
    rowPool     = {}
    for bi, def in ipairs(BOARD_DEFS) do
        local xOfs = startX + (bi - 1) * (BOARD_W + BOARD_PAD)
        local bf, rows = MakeBoard(panel, def, xOfs)
        boardFrames[bi] = bf
        rowPool[bi]     = rows
    end

    -- My M+ Stats section
    A.MyMPlus.Build(panel)

    -- Dungeon teleport buttons (bottom bar)
    A.Teleports.Build(panel)

    -- Last updated (anchored above My M+ Stats area)
    lastUpdFS = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lastUpdFS:SetPoint("BOTTOMLEFT", panel, 12, 8)
    lastUpdFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
    lastUpdFS:SetText("Last updated: --")

    -- Refresh button (right side, bottom)
    refreshBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    refreshBtn:SetSize(120, 26)
    refreshBtn:SetPoint("BOTTOMRIGHT", panel, -12, 30)
    refreshBtn:SetText("Refresh My Data")
    refreshBtn:SetScript("OnClick", function()
        A.Comms.BroadcastLeaderboard()
        LB.Refresh()
    end)

    -- /gkeys button (below Refresh, right side)
    gkeysBtn = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    gkeysBtn:SetSize(120, 26)
    gkeysBtn:SetPoint("BOTTOMRIGHT", panel, -12, 2)
    gkeysBtn:SetText("/gkeys")
    gkeysBtn:SetScript("OnClick", function()
        A.Keystones.RequestKeystones()
        A.Keystones.ShowPopup()
    end)
    gkeysBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:SetText("Guild Keystones", 1, 1, 1)
        GameTooltip:AddLine("View online guild members' current keystones.", t.textMuted.r, t.textMuted.g, t.textMuted.b, true)
        GameTooltip:Show()
    end)
    gkeysBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    panel:Hide()
    return panel
end

function LB.Show()
    if panel then panel:Show() end
end

function LB.Hide()
    if panel then panel:Hide() end
end
