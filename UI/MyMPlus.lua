-- UI/MyMPlus.lua
-- "My M+ Stats" bottom section: rating, keystone, season best icons.

local A = AthGuild
A.MyMPlus = {}
local MP = A.MyMPlus

local personalFrame = nil
local ratingFS      = nil
local keystoneFS    = nil
local seasonIcons   = {}

local PERSONAL_H = 100
local ICON_SIZE   = 36

local function T() return A.GetTheme() end
local function S() return A.GetShared() end
local function U() return A.GetUtils() end

-- Resolve dungeon name and texture from a challenge mode map ID.
-- Tries GetMapUIInfo first (Midnight/TWW), falls back to GetMapInfo (legacy).
local function GetMapNameAndTexture(mapID)
    if not mapID then return nil, nil end

    -- Modern API: C_ChallengeMode.GetMapUIInfo(mapID) -> name, id, timeLimit, texture, bgTexture
    if C_ChallengeMode.GetMapUIInfo then
        local ok, name, _, _, tex = pcall(C_ChallengeMode.GetMapUIInfo, mapID)
        if ok and name and name ~= "" then
            return name, tex
        end
    end

    -- Legacy fallback: C_ChallengeMode.GetMapInfo(mapID) -> name, id, timeLimit, texture
    if C_ChallengeMode.GetMapInfo then
        local ok, name, _, _, tex = pcall(C_ChallengeMode.GetMapInfo, mapID)
        if ok and name and name ~= "" then
            return name, tex
        end
    end

    return nil, nil
end

-- Get the best timed key level for a given map this season.
-- Tries multiple API approaches for compatibility.
local function GetSeasonBestLevel(mapID)
    if not mapID or not C_MythicPlus then return 0 end

    -- Approach 1: GetSeasonBestAffixScoreInfoForMap (modern, returns array of affix score tables)
    if C_MythicPlus.GetSeasonBestAffixScoreInfoForMap then
        local ok, infos = pcall(C_MythicPlus.GetSeasonBestAffixScoreInfoForMap, mapID)
        if ok and infos then
            local best = 0
            for _, info in ipairs(infos) do
                local lvl = info.level or 0
                if lvl > best then best = lvl end
            end
            if best > 0 then return best end
        end
    end

    -- Approach 2: GetSeasonBestForMap (may return table or number)
    if C_MythicPlus.GetSeasonBestForMap then
        local ok, result = pcall(C_MythicPlus.GetSeasonBestForMap, mapID)
        if ok and result then
            if type(result) == "table" then
                return result.level or result.keystoneLevel or result.bestLevel or 0
            elseif type(result) == "number" then
                return result
            end
        end
    end

    return 0
end

-- ── Refresh ──────────────────────────────────────────────────────────────────

function MP.Refresh()
    if not personalFrame then return end
    local t = T()

    -- Rating
    local rating = 0
    if C_PlayerInfo and C_PlayerInfo.GetPlayerMythicPlusRatingSummary then
        local ok, summary = pcall(C_PlayerInfo.GetPlayerMythicPlusRatingSummary, "player")
        if ok and summary then
            rating = math.floor(summary.currentSeasonScore or 0)
        end
    end

    local rr, rg, rb = t.gold.r, t.gold.g, t.gold.b
    if C_PlayerInfo and C_PlayerInfo.GetPlayerMythicPlusRatingColor and rating > 0 then
        local okC, col = pcall(C_PlayerInfo.GetPlayerMythicPlusRatingColor, rating)
        if okC and col then rr, rg, rb = col.r, col.g, col.b end
    end

    ratingFS:SetText(rating > 0 and tostring(rating) or "--")
    ratingFS:SetTextColor(rr, rg, rb)

    -- Keystone
    local ksText = "Keystone: --"
    if C_MythicPlus then
        local ksMapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
        local ksLevel = C_MythicPlus.GetOwnedKeystoneLevel()
        if ksMapID and ksLevel then
            local name = GetMapNameAndTexture(ksMapID)
            ksText = "Keystone: " .. (name or "Unknown") .. "  +" .. ksLevel
        end
    end
    keystoneFS:SetText(ksText)

    -- Season best dungeon icons
    for _, slot in ipairs(seasonIcons) do slot.frame:Hide() end

    if not C_ChallengeMode or not C_ChallengeMode.GetMapTable then return end
    local mapTable = C_ChallengeMode.GetMapTable()
    if not mapTable then return end

    local xOfs = 8
    for i, mapID in ipairs(mapTable) do
        local slot = seasonIcons[i]
        if not slot then break end

        local name, tex = GetMapNameAndTexture(mapID)
        if name then
            local bestLevel = GetSeasonBestLevel(mapID)

            slot.iconTex:SetTexture(tex or 134400)
            slot.levelFS:SetText(bestLevel > 0 and ("+" .. bestLevel) or "--")
            slot.frame._name  = name
            slot.frame._level = bestLevel > 0 and bestLevel or nil

            slot.frame:ClearAllPoints()
            slot.frame:SetPoint("BOTTOMLEFT", personalFrame, "BOTTOMLEFT", xOfs, 8)
            slot.frame:Show()
            xOfs = xOfs + ICON_SIZE + 4
        end
    end
end

-- ── Build ────────────────────────────────────────────────────────────────────

function MP.Build(parent)
    if personalFrame then return end
    local t = T()
    local s = S()

    personalFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    -- Anchor above the teleport frame; Teleports.lua sets this after building
    personalFrame:SetPoint("BOTTOMLEFT",  parent, "BOTTOMLEFT",  8, 110)
    personalFrame:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -8, 110)
    A._personalFrame = personalFrame  -- expose for Teleports to re-anchor
    personalFrame:SetHeight(PERSONAL_H)
    s.SetBackdrop(personalFrame, t.bgPanel, t.borderDim)

    local PAD = 8

    local titleFS = personalFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    titleFS:SetPoint("TOPLEFT", personalFrame, PAD, -PAD)
    titleFS:SetTextColor(t.accent.r, t.accent.g, t.accent.b)
    titleFS:SetText("My M+ Stats")

    local ratingLbl = personalFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    ratingLbl:SetPoint("TOPLEFT", personalFrame, PAD, -PAD - 18)
    ratingLbl:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
    ratingLbl:SetText("Rating:")

    ratingFS = personalFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    ratingFS:SetPoint("LEFT", ratingLbl, "RIGHT", 6, -1)
    ratingFS:SetTextColor(t.gold.r, t.gold.g, t.gold.b)
    ratingFS:SetText("--")

    keystoneFS = personalFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    keystoneFS:SetPoint("LEFT", ratingFS, "RIGHT", 20, 1)
    keystoneFS:SetTextColor(t.textPri.r, t.textPri.g, t.textPri.b)
    keystoneFS:SetText("Keystone: --")

    local sbLbl = personalFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sbLbl:SetPoint("BOTTOMLEFT", personalFrame, PAD, ICON_SIZE + PAD + 2)
    sbLbl:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
    sbLbl:SetText("Season Best:")

    -- Pre-create icon slots
    for i = 1, 16 do
        local f = CreateFrame("Frame", nil, personalFrame, "BackdropTemplate")
        f:SetSize(ICON_SIZE, ICON_SIZE)
        s.SetBackdrop(f, t.bgHeader, t.borderDim)

        local ico = f:CreateTexture(nil, "ARTWORK")
        ico:SetPoint("TOPLEFT",     f, 1,  -1)
        ico:SetPoint("BOTTOMRIGHT", f, -1,  1)
        ico:SetTexCoord(0.08, 0.92, 0.08, 0.92)

        local lvl = f:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
        lvl:SetPoint("BOTTOMRIGHT", f, -2, 2)
        lvl:SetJustifyH("RIGHT")
        lvl:SetTextColor(t.gold.r, t.gold.g, t.gold.b)

        f:EnableMouse(true)
        f:SetScript("OnEnter", function(self)
            if self._name then
                GameTooltip:SetOwner(self, "ANCHOR_TOP")
                GameTooltip:SetText(self._name, 1, 1, 1)
                if self._level then
                    GameTooltip:AddLine("Best Key: +" .. self._level, t.gold.r, t.gold.g, t.gold.b)
                end
                GameTooltip:Show()
            end
        end)
        f:SetScript("OnLeave", function() GameTooltip:Hide() end)
        f:Hide()

        seasonIcons[i] = { frame = f, iconTex = ico, levelFS = lvl }
    end
end
