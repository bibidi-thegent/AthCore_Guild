-- UI/Teleports.lua
-- Dungeon teleport buttons with expansion dropdown and season rows.
-- Most recent season on top, oldest on bottom.
-- Frame grows upward; My M+ Stats repositions above it.

local A = AthGuild
A.Teleports = {}
local TP = A.Teleports

local teleportFrame   = nil
local expansionDD     = nil
local seasonContainer = nil
local seasonRows      = {}
local btnCounter      = 0
local parentFrame     = nil  -- the leaderboard panel

local BTN_SIZE = 30
local BTN_PAD  = 3
local ROW_H    = BTN_SIZE + 20
local HEADER_H = 22  -- title + dropdown row

local function T() return A.GetTheme() end
local function S() return A.GetShared() end

local function GetSpellIcon(spellID)
    if not spellID then return 134400 end
    if C_Spell and C_Spell.GetSpellInfo then
        local info = C_Spell.GetSpellInfo(spellID)
        if info and info.iconID then return info.iconID end
    end
    local ok, _, _, icon = pcall(GetSpellInfo, spellID)
    if ok and icon then return icon end
    return 134400
end

-- ── Reposition My M+ Stats above the teleport frame ─────────────────────────

local function RepositionMyMPlus()
    if not A._personalFrame or not teleportFrame then return end
    local teleH = teleportFrame:GetHeight()
    local gap = teleH + 8 + 4  -- teleport frame height + bottom pad + spacing
    A._personalFrame:ClearAllPoints()
    A._personalFrame:SetPoint("BOTTOMLEFT",  parentFrame, "BOTTOMLEFT",  8, gap)
    A._personalFrame:SetPoint("BOTTOMRIGHT", parentFrame, "BOTTOMRIGHT", -8, gap)
end

-- ── Build a single season row (label + icon buttons) ─────────────────────────

local function BuildSeasonRow(parent, seasonData, yOfs)
    local t = T()
    local s = S()

    local row = CreateFrame("Frame", nil, parent)
    row:SetPoint("TOPLEFT", parent, 0, yOfs)
    row:SetPoint("TOPRIGHT", parent, 0, yOfs)
    row:SetHeight(ROW_H)

    local labelFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    labelFS:SetPoint("TOPLEFT", row, 4, -2)
    labelFS:SetTextColor(t.accent.r, t.accent.g, t.accent.b)
    labelFS:SetText(seasonData.label)

    local xOfs = 4
    local btns = {}
    for _, dg in ipairs(seasonData.dungeons) do
        btnCounter = btnCounter + 1
        local btnName = "AthGuildTeleportBtn" .. btnCounter

        local btn = CreateFrame("Button", btnName, row, "SecureActionButtonTemplate, BackdropTemplate")
        btn:SetSize(BTN_SIZE, BTN_SIZE)
        btn:SetPoint("TOPLEFT", row, xOfs, -16)
        btn:RegisterForClicks("AnyUp", "AnyDown")
        s.SetBackdrop(btn, t.bgHeader, t.borderDim)

        local ico = btn:CreateTexture(nil, "ARTWORK")
        ico:SetPoint("TOPLEFT", 1, -1)
        ico:SetPoint("BOTTOMRIGHT", -1, 1)
        ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        ico:SetTexture(GetSpellIcon(dg.spellID))

        btn:SetAttribute("type", "spell")
        btn:SetAttribute("spell", dg.spellName)

        btn:HookScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:SetText(dg.name, 1, 1, 1)
            GameTooltip:AddLine(dg.spellName, t.accent.r, t.accent.g, t.accent.b)
            local isUsable = C_Spell and C_Spell.IsSpellUsable and C_Spell.IsSpellUsable(dg.spellID)
            if isUsable then
                GameTooltip:AddLine("Click to teleport", t.green.r, t.green.g, t.green.b)
            else
                GameTooltip:AddLine("Not yet unlocked", t.red.r, t.red.g, t.red.b)
            end
            GameTooltip:Show()
        end)
        btn:HookScript("OnLeave", function() GameTooltip:Hide() end)

        local isUsable = false
        if C_Spell and C_Spell.IsSpellUsable then
            local ok, result = pcall(C_Spell.IsSpellUsable, dg.spellID)
            if ok then isUsable = result end
        end
        ico:SetDesaturated(not isUsable)
        ico:SetAlpha(isUsable and 1.0 or 0.4)

        btn._icon = ico
        btn._spellID = dg.spellID
        table.insert(btns, btn)
        xOfs = xOfs + BTN_SIZE + BTN_PAD
    end

    row._btns = btns
    return row
end

-- ── Show an expansion's seasons ──────────────────────────────────────────────

local function ShowExpansion(expansionData)
    for _, row in ipairs(seasonRows) do
        if row._btns then
            for _, btn in ipairs(row._btns) do btn:Hide() end
        end
        row:Hide()
    end
    wipe(seasonRows)

    if not expansionData or not expansionData.seasons then return end

    local yOfs = 0
    for _, season in ipairs(expansionData.seasons) do
        local row = BuildSeasonRow(seasonContainer, season, yOfs)
        table.insert(seasonRows, row)
        yOfs = yOfs - ROW_H
    end

    local totalH = #expansionData.seasons * ROW_H
    seasonContainer:SetHeight(math.max(1, totalH))

    -- Resize teleport frame to fit
    teleportFrame:SetHeight(totalH + HEADER_H)

    -- Push My M+ Stats up
    RepositionMyMPlus()

    -- Resize the main Guild window if needed to prevent overlap
    -- Bottom sections: teleport frame + gap + My M+ Stats (100) + gap + buttons area (60)
    -- Plus top area: header (36) + note (20) + boards (280)
    local mainFrame = A.MainFrame and A.MainFrame.GetFrame and A.MainFrame.GetFrame()
    if mainFrame then
        local teleH = totalH + HEADER_H
        local bottomH = teleH + 8 + 100 + 8 + 60 + 8  -- teleport + mplus + buttons + padding
        local topH = 36 + 20 + 280 + 8  -- header + note + boards + padding
        local minH = topH + bottomH
        local curH = mainFrame:GetHeight()
        if curH < minH then
            mainFrame:SetHeight(minH)
            if A.DB and A.DB.window then
                A.DB.window.height = minH
            end
        end
    end
end

-- ── Build ────────────────────────────────────────────────────────────────────

function TP.Build(parent)
    if teleportFrame then return end
    local t = T()
    local s = S()
    parentFrame = parent

    teleportFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    teleportFrame:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 8, 8)
    teleportFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -170, 8)
    teleportFrame:SetHeight(ROW_H + HEADER_H)
    s.SetBackdrop(teleportFrame, t.bgPanel, t.borderDim)

    -- Title
    local titleFS = teleportFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    titleFS:SetPoint("TOPLEFT", teleportFrame, 8, -4)
    titleFS:SetTextColor(t.accent.r, t.accent.g, t.accent.b)
    titleFS:SetText("Dungeon Teleports")

    -- Expansion dropdown
    if s and s.MakeDropdown then
        expansionDD = s.MakeDropdown(teleportFrame, 150, 20, "Expansion", function(val)
            if not A.TeleportExpansions then return end
            for _, exp in ipairs(A.TeleportExpansions) do
                if exp.key == val then
                    ShowExpansion(exp)
                    return
                end
            end
        end)
        expansionDD:SetPoint("TOPRIGHT", teleportFrame, -4, -2)

        local items = {}
        if A.TeleportExpansions then
            for _, exp in ipairs(A.TeleportExpansions) do
                table.insert(items, { text = exp.label, value = exp.key })
            end
        end
        expansionDD:Populate(items)
        expansionDD:SetValue("midnight", "Midnight")
    end

    -- Season container
    seasonContainer = CreateFrame("Frame", nil, teleportFrame)
    seasonContainer:SetPoint("TOPLEFT", teleportFrame, 4, -HEADER_H)
    seasonContainer:SetPoint("TOPRIGHT", teleportFrame, -4, -HEADER_H)
    seasonContainer:SetHeight(ROW_H)

    -- Default: Midnight
    if A.TeleportExpansions and A.TeleportExpansions[1] then
        ShowExpansion(A.TeleportExpansions[1])
    end

    C_Timer.After(2, function() TP.UpdateAvailability() end)
end

-- ── Update availability ──────────────────────────────────────────────────────

function TP.UpdateAvailability()
    for _, row in ipairs(seasonRows) do
        if row._btns then
            for _, btn in ipairs(row._btns) do
                if btn._icon and btn._spellID then
                    local isUsable = false
                    if C_Spell and C_Spell.IsSpellUsable then
                        local ok, result = pcall(C_Spell.IsSpellUsable, btn._spellID)
                        if ok then isUsable = result end
                    end
                    btn._icon:SetDesaturated(not isUsable)
                    btn._icon:SetAlpha(isUsable and 1.0 or 0.4)
                end
            end
        end
    end
end
