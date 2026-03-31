-- UI/Roster.lua
-- Guild online roster displayed as a left-column panel.

local A = AthGuild
A.Roster = {}
local Roster = A.Roster

local panel       = nil
local rosterSF, rosterChild = nil, nil
local summaryFS   = nil
local rosterRows  = {}

local ROW_H = 22

local function T() return A.GetTheme() end
local function U() return A.GetUtils() or AthCore.Utils end
local function S() return A.GetShared() or AthCore.Shared end

-- ── Right-click menu ─────────────────────────────────────────────────────────

local function OpenRightClickMenu(name)
    MenuUtil.CreateContextMenu(UIParent, function(owner, rootDesc)
        rootDesc:CreateTitle(name)
        rootDesc:CreateButton("Whisper", function()
            ChatFrame_OpenChat("/w " .. name .. " ", DEFAULT_CHAT_FRAME)
        end)
        rootDesc:CreateButton("Invite to Party", function()
            InviteUnit(name)
        end)
    end)
end

-- ── Roster row builder ───────────────────────────────────────────────────────

local function GetOrCreateRosterRow(index)
    local row = rosterRows[index]
    if not row then
        local t = T()
        row = CreateFrame("Button", nil, rosterChild, "BackdropTemplate")
        row:SetHeight(ROW_H)
        S().SetBackdrop(row, index % 2 == 0 and t.rowEven or t.rowOdd, nil)
        row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

        local nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        nameFS:SetPoint("LEFT", 6, 0)
        nameFS:SetPoint("RIGHT", -36, 0)
        nameFS:SetJustifyH("LEFT")
        row._nameFS = nameFS

        local lvlFS = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        lvlFS:SetPoint("RIGHT", -4, 0)
        lvlFS:SetWidth(32)
        lvlFS:SetJustifyH("RIGHT")
        lvlFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
        row._lvlFS = lvlFS

        row:SetScript("OnEnter", function(self)
            self:SetBackdropColor(t.rowHover.r, t.rowHover.g, t.rowHover.b, t.rowHover.a)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(self._memberName or "", 1, 1, 1)
            if self._zone and self._zone ~= "" then
                GameTooltip:AddLine(self._zone, t.textMuted.r, t.textMuted.g, t.textMuted.b)
            end
            if self._rank then
                GameTooltip:AddLine(self._rank, t.gold.r, t.gold.g, t.gold.b)
            end
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function(self)
            local idx = self._index
            if idx and idx % 2 == 0 then
                self:SetBackdropColor(t.rowEven.r, t.rowEven.g, t.rowEven.b, t.rowEven.a)
            else
                self:SetBackdropColor(t.rowOdd.r, t.rowOdd.g, t.rowOdd.b, t.rowOdd.a)
            end
            GameTooltip:Hide()
        end)
        row:SetScript("OnClick", function(self, btn)
            if btn == "LeftButton" then
                if self._memberName then
                    ChatFrame_OpenChat("/w " .. self._memberName .. " ", DEFAULT_CHAT_FRAME)
                end
            elseif btn == "RightButton" then
                if self._memberName then
                    OpenRightClickMenu(self._memberName)
                end
            end
        end)

        rosterRows[index] = row
    end
    return row
end

-- ── Refresh ──────────────────────────────────────────────────────────────────

function Roster.Refresh()
    if not panel then return end
    local u = U()
    local t = T()

    C_GuildInfo.GuildRoster()

    local members = u.GetOnlineMembers()
    table.sort(members, function(a, b) return a.name < b.name end)

    for _, row in ipairs(rosterRows) do row:Hide() end

    local totalH = 0
    for i, m in ipairs(members) do
        local row = GetOrCreateRosterRow(i)
        row:SetPoint("TOPLEFT",  rosterChild, 0, -totalH)
        row:SetPoint("TOPRIGHT", rosterChild, 0, -totalH)
        row._memberName = m.name
        row._index      = i
        row._zone       = m.zone
        row._rank       = m.rank
        local r, g, b   = u.ClassColor(m.class)
        row._nameFS:SetText(m.name)
        row._nameFS:SetTextColor(r, g, b)
        row._lvlFS:SetText(tostring(m.level or "?"))
        row:Show()
        totalH = totalH + ROW_H
    end

    rosterChild:SetHeight(math.max(totalH, 1))

    -- Rank summary
    local summary = u.GetRosterSummary()
    local lines = { "Online: " .. summary.totalOnline }
    local rankNames = {}
    for rn in pairs(summary.byRank) do table.insert(rankNames, rn) end
    table.sort(rankNames)
    for _, rn in ipairs(rankNames) do
        table.insert(lines, "  " .. rn .. ": " .. summary.byRank[rn])
    end
    summaryFS:SetText(table.concat(lines, "\n"))
end

-- ── Build ────────────────────────────────────────────────────────────────────
-- parent = the left-column frame from MainFrame

function Roster.Build(parent)
    if panel then return panel end

    local s = S()
    local t = T()

    panel = CreateFrame("Frame", nil, parent)
    panel:SetAllPoints(parent)

    -- Title
    s.MakeLabel(panel, "Online Members", "TOPLEFT", 6, -4, "small")

    -- Summary at bottom
    local SUMMARY_H = 80
    summaryFS = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    summaryFS:SetPoint("BOTTOMLEFT",  panel, 4, 4)
    summaryFS:SetPoint("BOTTOMRIGHT", panel, -4, 4)
    summaryFS:SetHeight(SUMMARY_H)
    summaryFS:SetJustifyH("LEFT")
    summaryFS:SetJustifyV("TOP")
    summaryFS:SetTextColor(t.textMuted.r, t.textMuted.g, t.textMuted.b)
    summaryFS:SetText("Online: 0")

    -- Divider above summary
    local divLine = panel:CreateTexture(nil, "OVERLAY")
    divLine:SetHeight(1)
    divLine:SetPoint("BOTTOMLEFT",  summaryFS, "TOPLEFT",  0, 4)
    divLine:SetPoint("BOTTOMRIGHT", summaryFS, "TOPRIGHT", 0, 4)
    divLine:SetColorTexture(t.borderDim.r, t.borderDim.g, t.borderDim.b, t.borderDim.a)

    -- Roster scroll area (fills space between title and divider)
    local sfWidth = parent:GetWidth() - 4
    rosterSF, rosterChild = s.MakeScrollFrame(panel, 0, -20, sfWidth, 10, 0)
    rosterSF:ClearAllPoints()
    rosterSF:SetPoint("TOPLEFT",     panel, 0, -20)
    rosterSF:SetPoint("BOTTOMLEFT",  divLine, "TOPLEFT", 0, 4)
    rosterSF:SetPoint("RIGHT",       panel, 0, 0)
    rosterChild:SetWidth(sfWidth - 20)

    panel:Hide()
    return panel
end

function Roster.Show()
    if panel then panel:Show() end
end

function Roster.Hide()
    if panel then panel:Hide() end
end
