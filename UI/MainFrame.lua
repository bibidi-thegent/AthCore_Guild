-- UI/MainFrame.lua
-- Single combined view: Roster (left) + Leaderboard (right).
-- Keystones is a separate popup via /gkeys button.

local A = AthGuild
A.MainFrame = {}
local MF = A.MainFrame

local frame = nil

local ROSTER_W = 200  -- left column width

local function GetT() return A.GetTheme() end
local function GetS()
    local S = A.GetShared()
    if S then return S end
    return nil
end

-- ── Build ────────────────────────────────────────────────────────────────────

function MF.Build()
    if frame then return end

    local S = GetS()
    local T = GetT()

    -- Create window
    if S and S.MakeModuleWindow then
        frame = S.MakeModuleWindow("AthGuildMainFrame", "Guild", A.DB.window.width, A.DB.window.height, A.DB.window)
    else
        frame = CreateFrame("Frame", "AthGuildMainFrame", UIParent, "BackdropTemplate")
        frame:SetSize(A.DB.window.width or 890, A.DB.window.height or 695)
        frame:SetPoint("CENTER")
        frame:SetMovable(true)
        frame:EnableMouse(true)
        frame:SetClampedToScreen(true)
        frame:SetFrameStrata("MEDIUM")
        if frame.SetBackdrop then
            frame:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8X8",
                edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 2,
            })
            frame:SetBackdropColor(T.bg.r, T.bg.g, T.bg.b, T.bg.a)
            frame:SetBackdropBorderColor(T.border.r, T.border.g, T.border.b, T.border.a)
        end
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
        tinsert(UISpecialFrames, "AthGuildMainFrame")
        local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
        close:SetPoint("TOPRIGHT", -2, -2)
        close:SetSize(28, 28)
        frame:Hide()
    end

    -- Resize grip
    if S and S.MakeResizeGrip then
        S.MakeResizeGrip(frame, 700, 500, A.DB.window)
    end

    -- Content area (below header bar)
    local content = CreateFrame("Frame", nil, frame)
    content:SetPoint("TOPLEFT",     frame, 0, -36)
    content:SetPoint("BOTTOMRIGHT", frame, 0, 0)

    -- ── LEFT: Roster column ──────────────────────────────────────────────
    local rosterCol = CreateFrame("Frame", nil, content, "BackdropTemplate")
    rosterCol:SetPoint("TOPLEFT",    content, 4, -4)
    rosterCol:SetPoint("BOTTOMLEFT", content, 4,  4)
    rosterCol:SetWidth(ROSTER_W)
    if S then S.SetBackdrop(rosterCol, T.bgPanel, T.borderDim) end

    -- Build roster into the left column
    A.Roster.Build(rosterCol)

    -- ── RIGHT: Leaderboard area ──────────────────────────────────────────
    local lbArea = CreateFrame("Frame", nil, content)
    lbArea:SetPoint("TOPLEFT",     rosterCol, "TOPRIGHT",    4, 0)
    lbArea:SetPoint("BOTTOMRIGHT", content,   "BOTTOMRIGHT", -4, 4)

    -- Build leaderboard into the right area
    A.Leaderboard.Build(lbArea)

    -- Build keystones popup (separate window, hidden)
    A.Keystones.BuildPopup()

    -- Show both panels
    A.Roster.Show()
    A.Leaderboard.Show()

    -- Initial refresh
    A.Roster.Refresh()
    A.Leaderboard.Refresh()
end

-- ── Public API ───────────────────────────────────────────────────────────────

function MF.GetFrame()
    return frame
end

function MF.Show()
    if not frame then MF.Build() end
    frame:Show()
    A.Roster.Refresh()
    A.Leaderboard.Refresh()
end

function MF.Hide()
    if frame then frame:Hide() end
end

function MF.Toggle()
    if not frame then MF.Build() end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        A.Roster.Refresh()
        A.Leaderboard.Refresh()
    end
end

function MF.IsShown()
    return frame and frame:IsShown()
end
