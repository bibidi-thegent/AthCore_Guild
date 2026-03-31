-- Comms.lua
-- Guild leaderboard and keystone sync for AthGuild.

local A = AthGuild

A.Comms = {}
local C = A.Comms

local PREFIX = "Athenaeum"

-- ── Helpers ────────────────────────────────────────────────────────────────────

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

local function GetSeasonBestLevel(mapID)
    if not mapID or not C_MythicPlus then return 0 end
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
    if C_MythicPlus.GetSeasonBestForMap then
        local ok, result = pcall(C_MythicPlus.GetSeasonBestForMap, mapID)
        if ok and result then
            if type(result) == "table" then
                return result.level or result.keystoneLevel or 0
            elseif type(result) == "number" then
                return result
            end
        end
    end
    return 0
end

-- ── Gather M+ stats from the API ──────────────────────────────────────────────

local function GatherMPlusData()
    local score, highKey, totalRuns = 0, 0, 0

    -- Rating
    if C_PlayerInfo and C_PlayerInfo.GetPlayerMythicPlusRatingSummary then
        local ok, summary = pcall(C_PlayerInfo.GetPlayerMythicPlusRatingSummary, "player")
        if ok and summary then
            score = math.floor(summary.currentSeasonScore or 0)
        end
    end

    -- Highest key from season best per map
    if C_MythicPlus and C_ChallengeMode and C_ChallengeMode.GetMapTable then
        local mapTable = C_ChallengeMode.GetMapTable()
        if mapTable then
            for _, mapID in ipairs(mapTable) do
                local level = GetSeasonBestLevel(mapID)
                if level > highKey then highKey = level end
            end
        end
    end

    -- Total runs from C_MythicPlus.GetRunHistory if available
    if C_MythicPlus and C_MythicPlus.GetRunHistory then
        local ok, history = pcall(C_MythicPlus.GetRunHistory, false, true)
        if ok and history then
            totalRuns = #history
        end
        local ok2, seasonHistory = pcall(C_MythicPlus.GetRunHistory, false, false)
        if ok2 and seasonHistory then
            totalRuns = #seasonHistory
        end
    end

    return score, highKey, totalRuns
end

-- ── Leaderboard broadcast ─────────────────────────────────────────────────────

function C.BroadcastLeaderboard()
    if not IsInGuild() then return end

    local score, highKey, totalRuns = GatherMPlusData()

    local payload = {
        name      = UnitName("player"),
        score     = score,
        highKey   = highKey,
        totalRuns = totalRuns,
        ts        = time(),
    }

    -- Store own data locally too
    local myName = UnitName("player") or ""
    A.DB.leaderboard[myName] = {
        score     = score,
        highKey   = highKey,
        totalRuns = totalRuns,
        ts        = time(),
    }

    -- Send via AthCore if available
    if _G["AthCore"] and AthCore.Comms and AthCore.Comms.Send then
        AthCore.Comms.Send("GUILD", "LB", payload)
        return
    end

    -- Standalone fallback
    C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
    local parts = {}
    for k, v in pairs(payload) do
        table.insert(parts, tostring(k) .. "=" .. tostring(v))
    end
    C_ChatInfo.SendAddonMessage(PREFIX, "LB:" .. table.concat(parts, "|"), "GUILD")
end

-- ── Keystone broadcast (for /gkeys) ──────────────────────────────────────────

function C.BroadcastKeystone()
    if not IsInGuild() then return end

    local dungeonName = "None"
    local level = 0

    if C_MythicPlus then
        local mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID()
        local lvl   = C_MythicPlus.GetOwnedKeystoneLevel()
        if mapID then
            local name = GetMapName(mapID)
            if name then dungeonName = name end
        end
        if lvl then level = lvl end
    end

    local payload = {
        name    = UnitName("player") or "",
        dungeon = dungeonName,
        level   = level,
        ts      = time(),
    }

    if _G["AthCore"] and AthCore.Comms and AthCore.Comms.Send then
        AthCore.Comms.Send("GUILD", "KS", payload)
    else
        C_ChatInfo.RegisterAddonMessagePrefix(PREFIX)
        local parts = {}
        for k, v in pairs(payload) do
            table.insert(parts, tostring(k) .. "=" .. tostring(v))
        end
        C_ChatInfo.SendAddonMessage(PREFIX, "KS:" .. table.concat(parts, "|"), "GUILD")
    end
end

-- ── Incoming handler registration ─────────────────────────────────────────────

function C.Init()
    -- Register handlers with AthCore if available
    if _G["AthCore"] and AthCore.Comms then
        AthCore.Comms.RegisterHandler("LB", function(data, senderShort, myName)
            if senderShort == myName then return end
            A.DB.leaderboard[senderShort] = {
                score     = tonumber(data.score)    or 0,
                highKey   = tonumber(data.highKey)  or 0,
                totalRuns = tonumber(data.totalRuns) or 0,
                ts        = tonumber(data.ts)       or 0,
            }
            if A.Leaderboard and A.Leaderboard.Refresh then
                A.Leaderboard.Refresh()
            end
        end)

        AthCore.Comms.RegisterHandler("KS", function(data, senderShort, myName)
            if senderShort == myName then return end
            A._keystones = A._keystones or {}
            A._keystones[senderShort] = {
                dungeon = data.dungeon or "None",
                level   = tonumber(data.level) or 0,
                ts      = tonumber(data.ts) or 0,
            }
            if A.Keystones and A.Keystones.Refresh then
                A.Keystones.Refresh()
            end
        end)
    end

    -- Seed own leaderboard entry with real data
    local score, highKey, totalRuns = GatherMPlusData()
    local myName = UnitName("player") or ""
    A.DB.leaderboard[myName] = {
        score     = score,
        highKey   = highKey,
        totalRuns = totalRuns,
        ts        = time(),
    }
end
