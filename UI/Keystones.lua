-- UI/Keystones.lua
-- Popup window showing online guild members' current keystones.
-- Triggered via /gkeys command or the /gkeys button on the leaderboard.

local A = AthGuild
A.Keystones = {}
local KS = A.Keystones

local popup         = nil
local listSF, listChild = nil, nil
local statusFS      = nil
local rows          = {}

local ROW_H = 24

local function T() return A.GetTheme() end
local function S() return A.GetShared() end
local function U() return A.GetUtils() end

-- ── Refresh ──────────────────────────────────────────────────────────────────

function KS.Refresh()
    if not popup or not popup:IsShown() then return end
    local t = T()
    local u = U()

    -- Hide old rows
    for _, row in ipairs(rows) do row:Hide() end

    local keystones = A._keystones or {}

    -- Sort by level descending
    local sorted = {}
    for name, data in pairs(keystones) do
        table.insert(sorted, { name = name, dungeon = data.dungeon, level = data.level or 0 })
    end
    table.sort(sorted, function(a, b) return a.level > b.level end)

    local totalH = 0
    for i, ks in ipairs(sorted) do
        local row = rows[i]
        if not row then
            row = CreateFrame("Frame", nil, listChild, "BackdropTemplate")
            row:SetHeight(ROW_H)
            S().SetBackdrop(row, (i % 2 == 0) and t.rowEven or t.rowOdd, nil)

            local nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            nameFS:SetPoint("LEFT", 8, 0); nameFS:SetWidth(120); nameFS:SetJustifyH("LEFT")
            row._nameFS = nameFS

            local dungeonFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            dungeonFS:SetPoint("LEFT", 140, 0); dungeonFS:SetPoint("RIGHT", row, "RIGHT", -60, 0)
            dungeonFS:SetJustifyH("LEFT")
            row._dungeonFS = dungeonFS

            local levelFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            levelFS:SetPoint("RIGHT", -8, 0); levelFS:SetWidth(50); levelFS:SetJustifyH("RIGHT")
            row._levelFS = levelFS

            rows[i] = row
        end

        row:SetPoint("TOPLEFT",  listChild, 0, -totalH)
        row:SetPoint("TOPRIGHT", listChild, 0, -totalH)
        row._nameFS:SetText(ks.name)
        row._nameFS:SetTextColor(t.textPri.r, t.textPri.g, t.textPri.b)
        row._dungeonFS:SetText(ks.dungeon)
        row._dungeonFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)

        if ks.level > 0 then
            row._levelFS:SetText("+" .. ks.level)
            row._levelFS:SetTextColor(t.gold.r, t.gold.g, t.gold.b)
        else
            row._levelFS:SetText("None")
            row._levelFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
        end

        row:Show()
        totalH = totalH + ROW_H
    end

    listChild:SetHeight(math.max(totalH, 1))

    if #sorted > 0 then
        statusFS:SetText(#sorted .. " guild member(s) with keystone data.")
    else
        statusFS:SetText("No keystone data yet. Waiting for responses...")
    end
end

-- ── Seed own keystone locally ─────────────────────────────────────────────────

local function GetMapName(mapID)
    if not mapID then return nil end
    if C_ChallengeMode.GetMapUIInfo then
        local ok, name = pcall(C_ChallengeMode.GetMapUIInfo, mapID)
        if ok and name and name ~= "" then return name end
    end
    if C_ChallengeMode.GetMapInfo then
        local ok, name = pcall(C_ChallengeMode.GetMapInfo, mapID)
        if ok and name and name ~= "" then return name end
    end
    return nil
end

function KS.SeedOwnKeystone()
    if not C_MythicPlus then return end
    local myName = UnitName("player") or ""
    if myName == "" then return end

    local ksMapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
    local ksLevel = C_MythicPlus.GetOwnedKeystoneLevel()

    local dungeonName = "None"
    local level = 0

    if ksMapID then
        local name = GetMapName(ksMapID)
        if name then dungeonName = name end
    end
    if ksLevel then level = ksLevel end

    A._keystones = A._keystones or {}
    A._keystones[myName] = {
        dungeon = dungeonName,
        level   = level,
        ts      = time(),
    }
end

-- ── Request keystones from guild ─────────────────────────────────────────────

function KS.RequestKeystones()
    KS.SeedOwnKeystone()
    A.Comms.BroadcastKeystone()
    print("|cffFFD100[AthGuild]|r Requesting keystones from online guild members...")
end

-- ── Build popup ──────────────────────────────────────────────────────────────

function KS.BuildPopup()
    if popup then return end

    local t = T()
    local s = S()

    local POPUP_W = 480
    local POPUP_H = 420

    if s and s.MakeModuleWindow then
        popup = s.MakeModuleWindow("AthGuildKeystonesPopup", "Guild Keystones", POPUP_W, POPUP_H, nil)
    else
        popup = CreateFrame("Frame", "AthGuildKeystonesPopup", UIParent, "BackdropTemplate")
        popup:SetSize(POPUP_W, POPUP_H)
        popup:SetPoint("CENTER")
        popup:SetMovable(true)
        popup:EnableMouse(true)
        popup:SetClampedToScreen(true)
        popup:SetFrameStrata("HIGH")
        if popup.SetBackdrop then
            popup:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8X8",
                edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2,
            })
            popup:SetBackdropColor(t.bg.r, t.bg.g, t.bg.b, t.bg.a)
            popup:SetBackdropBorderColor(t.border.r, t.border.g, t.border.b, t.border.a)
        end
        popup:RegisterForDrag("LeftButton")
        popup:SetScript("OnDragStart", popup.StartMoving)
        popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
        tinsert(UISpecialFrames, "AthGuildKeystonesPopup")

        -- Header
        local hdr = CreateFrame("Frame", nil, popup, "BackdropTemplate")
        hdr:SetPoint("TOPLEFT", popup, 2, -2)
        hdr:SetPoint("TOPRIGHT", popup, -2, -2)
        hdr:SetHeight(32)
        if s then s.SetBackdrop(hdr, t.bgHeader, nil) end
        local titleFS = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        titleFS:SetPoint("LEFT", 12, 0)
        titleFS:SetTextColor(t.accent.r, t.accent.g, t.accent.b)
        local classHex = "CC66FF"
        local _, classKey = UnitClass("player")
        if classKey then
            local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classKey]
            if c then classHex = string.format("%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255) end
        end
        titleFS:SetText("|cffFFD100Athenaeum|r|cff" .. classHex .. ": Guild Keystones|r")
        local line = hdr:CreateTexture(nil, "OVERLAY")
        line:SetHeight(2)
        line:SetPoint("BOTTOMLEFT", hdr); line:SetPoint("BOTTOMRIGHT", hdr)
        line:SetColorTexture(t.border.r, t.border.g, t.border.b)

        -- Close button
        local close = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -2, -2)
        close:SetSize(28, 28)

        popup:Hide()
    end

    -- Column headers
    local colHdr = CreateFrame("Frame", nil, popup)
    colHdr:SetPoint("TOPLEFT", popup, 8, -40)
    colHdr:SetPoint("TOPRIGHT", popup, -8, -40)
    colHdr:SetHeight(18)

    local colName = colHdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    colName:SetPoint("LEFT", 8, 0); colName:SetWidth(120); colName:SetJustifyH("LEFT")
    colName:SetTextColor(t.accent.r, t.accent.g, t.accent.b); colName:SetText("Player")

    local colDungeon = colHdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    colDungeon:SetPoint("LEFT", 140, 0); colDungeon:SetJustifyH("LEFT")
    colDungeon:SetTextColor(t.accent.r, t.accent.g, t.accent.b); colDungeon:SetText("Dungeon")

    local colLevel = colHdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    colLevel:SetPoint("RIGHT", -8, 0); colLevel:SetWidth(50); colLevel:SetJustifyH("RIGHT")
    colLevel:SetTextColor(t.accent.r, t.accent.g, t.accent.b); colLevel:SetText("Level")

    -- Divider
    local div = popup:CreateTexture(nil, "OVERLAY")
    div:SetHeight(1)
    div:SetPoint("TOPLEFT", colHdr, "BOTTOMLEFT", 0, -2)
    div:SetPoint("TOPRIGHT", colHdr, "BOTTOMRIGHT", 0, -2)
    div:SetColorTexture(t.border.r, t.border.g, t.border.b)

    -- Scroll area
    listSF, listChild = S().MakeScrollFrame(popup, 8, -64, POPUP_W - 16, POPUP_H - 110, 0)

    -- Refresh button
    local reqBtn = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate")
    reqBtn:SetSize(160, 26)
    reqBtn:SetPoint("BOTTOMRIGHT", popup, -12, 10)
    reqBtn:SetText("Request Keystones")
    reqBtn:SetScript("OnClick", function()
        KS.RequestKeystones()
        C_Timer.After(2, function() KS.Refresh() end)
    end)

    -- Status line
    statusFS = popup:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusFS:SetPoint("BOTTOMLEFT", popup, 12, 16)
    statusFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
    statusFS:SetText("Use /gkeys or click Request to fetch guild keystones.")
end

-- ── Show / Hide ──────────────────────────────────────────────────────────────

function KS.ShowPopup()
    if not popup then KS.BuildPopup() end
    KS.SeedOwnKeystone()
    popup:SetFrameStrata("DIALOG")
    popup:SetFrameLevel(200)
    popup:Show()
    popup:Raise()
    KS.Refresh()
end

function KS.HidePopup()
    if popup then popup:Hide() end
end

function KS.TogglePopup()
    if not popup then KS.BuildPopup() end
    if popup:IsShown() then
        popup:Hide()
    else
        popup:Show()
        KS.Refresh()
    end
end

-- Legacy compat (old Build was called by MainFrame)
function KS.Build(parent)
    return CreateFrame("Frame", nil, parent) -- dummy
end
