-- Init.lua
-- Event wiring and AthCore registration for AthGuild.

local A = AthGuild

-- ── Slash commands ────────────────────────────────────────────────────────────

SLASH_ATHGUILD1 = "/athguild"

SlashCmdList["ATHGUILD"] = function()
    A.MainFrame.Toggle()
end

-- /gkeys opens the keystones popup
SLASH_GKEYS1 = "/gkeys"
SlashCmdList["GKEYS"] = function()
    A.Keystones.RequestKeystones()
    A.Keystones.ShowPopup()
end

-- ── Event frame ───────────────────────────────────────────────────────────────

local eventFrame = CreateFrame("Frame", "AthGuildEventFrame")

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("GUILD_ROSTER_UPDATE")

eventFrame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        local name = ...
        if name == "AthCore_Guild" then
            A.ConfigInit()
            A.Comms.Init()
            A.MainFrame.Build()

            -- Register with AthCore if available
            if _G["AthCore"] and AthCore.Registry then
                AthCore.Registry.RegisterModule({
                    id     = "AthGuild",
                    label  = "Guild",
                    icon   = "Interface\\Icons\\Achievement_GuildPerk_EverybodysFriend",
                    toggle = function() A.MainFrame.Toggle() end,
                    show   = function() A.MainFrame.Show() end,
                    hide   = function() A.MainFrame.Hide() end,
                    frame  = A.MainFrame.GetFrame(),
                    slash  = { "guild", "g" },
                    order  = 10,
                })
            end

            print("|cffFFD100[AthGuild]|r v" .. A.VERSION .. " loaded. |cffFFD700/athguild|r to open.")
        end

    elseif event == "PLAYER_LOGIN" then
        -- Broadcast leaderboard after a short delay
        C_Timer.After(5, function()
            A.Comms.BroadcastLeaderboard()
            A.Comms.BroadcastKeystone()
        end)

    elseif event == "GUILD_ROSTER_UPDATE" then
        if A.Roster and A.Roster.Refresh then
            A.Roster.Refresh()
        end
    end
end)
