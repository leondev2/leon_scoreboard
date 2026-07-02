local ESX = exports['es_extended']:getSharedObject()

local DiscordBotToken = "discordbottoken"

local profileCache = {}
local activityStartAt = {}

local function getDiscordId(source)
    for _, id in ipairs(GetPlayerIdentifiers(source)) do
        if string.sub(id, 1, 8) == "discord:" then
            return string.sub(id, 9)
        end
    end
    return nil
end

local function discordHeaders()
    if not DiscordBotToken or DiscordBotToken == "" then return nil end
    return { ["Authorization"] = "Bot " .. DiscordBotToken }
end

local function ensureActivityStart(source)
    source = tonumber(source)
    if not source then return os.time() end
    if not activityStartAt[source] then
        activityStartAt[source] = os.time()
    end
    return activityStartAt[source]
end

local function fetchDiscordProfile(source)
    if profileCache[source] then
        return profileCache[source].displayName, profileCache[source].avatarUrl
    end
    
    local discordId = getDiscordId(source)
    local fallbackName = GetPlayerName(source)
    local xPlayer = ESX.GetPlayerFromId(source)
    
    if xPlayer and xPlayer.getName then
        fallbackName = xPlayer.getName() or fallbackName
    end
    
    local avatarUrl = Config.DefaultAvatar
    local displayName = fallbackName
    
    if not discordId or not discordHeaders() then
        profileCache[source] = { displayName = displayName, avatarUrl = avatarUrl }
        return displayName, avatarUrl
    end
    
    local p = promise.new()
    PerformHttpRequest("https://discord.com/api/v10/users/" .. discordId, function(code, text)
        if code == 200 and text and text ~= "" then
            local ok, data = pcall(json.decode, text)
            if ok and data then
                local username = tostring(data.username or ""):gsub("^%s+", ""):gsub("%s+$", "")
                if username ~= "" then
                    displayName = username
                    local disc = data.discriminator
                    if disc and tostring(disc) ~= "" and tostring(disc) ~= "0" then
                        displayName = username .. "#" .. tostring(disc)
                    end
                end
                if data.avatar and data.avatar ~= "" then
                    local ext = string.sub(data.avatar, 1, 2) == "a_" and ".gif" or ".png"
                    avatarUrl = "https://cdn.discordapp.com/avatars/" .. discordId .. "/" .. data.avatar .. ext
                end
            end
        end
        profileCache[source] = { displayName = displayName, avatarUrl = avatarUrl }
        p:resolve(true)
    end, "GET", "", discordHeaders())
    Citizen.Await(p)
    
    return profileCache[source].displayName, profileCache[source].avatarUrl
end

ESX.RegisterServerCallback('leon:getScoreboardData', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    local totalPlayers = GetNumPlayerIndices()
    local maxPlayers = GetConvarInt("sv_maxclients", 32)
    local activeStaff = {}
    local players = GetPlayers()

    for _, playerId in ipairs(players) do
        local targetId = tonumber(playerId)
        local targetPlayer = ESX.GetPlayerFromId(targetId)
        if targetPlayer then
            local group = targetPlayer.getGroup()
            for _, g in ipairs(Config.StaffGroups) do
                if group == g then
                    local dname, av = fetchDiscordProfile(targetId)
                    table.insert(activeStaff, {
                        name = dname,
                        avatar = av
                    })
                    break
                end
            end
        end
    end

    local myName, myAvatar = fetchDiscordProfile(source)
    local startAt = ensureActivityStart(source)
    local elapsed = os.time() - startAt
    local remaining = Config.ActivityRewardSeconds - elapsed
    if remaining < 0 then remaining = 0 end

    cb({
        players = totalPlayers,
        maxPlayers = maxPlayers,
        job = xPlayer.job.label .. " - " .. xPlayer.job.grade_label,
        staff = activeStaff,
        avatar = myAvatar,
        name = myName,
        activityRemaining = remaining,
        activityReward = Config.ActivityRewardBank
    })
end)

CreateThread(function()
    while true do
        Wait(1000)
        for _, playerId in ipairs(GetPlayers()) do
            local src = tonumber(playerId)
            if src then
                local xPlayer = ESX.GetPlayerFromId(src)
                if xPlayer then
                    local startAt = ensureActivityStart(src)
                    local elapsed = os.time() - startAt
                    if elapsed >= Config.ActivityRewardSeconds then
                        local rewards = math.floor(elapsed / Config.ActivityRewardSeconds)
                        activityStartAt[src] = startAt + (rewards * Config.ActivityRewardSeconds)
                        xPlayer.addAccountMoney('bank', Config.ActivityRewardBank * rewards)
                        TriggerClientEvent('leon:activityRewardNotify', src)
                    end
                end
            end
        end
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    if profileCache[src] then profileCache[src] = nil end
    if activityStartAt[src] then activityStartAt[src] = nil end
end)
