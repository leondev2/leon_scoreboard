local ESX = exports['es_extended']:getSharedObject()
local scoreboardOpen = false

RegisterCommand('+showScoreboard', function()
    if scoreboardOpen then return end
    scoreboardOpen = true

    ESX.TriggerServerCallback('leon:getScoreboardData', function(data)
        if not scoreboardOpen then return end
        
        SendNUIMessage({
            action = "open",
            id = GetPlayerServerId(PlayerId()),
            players = data.players,
            maxPlayers = data.maxPlayers,
            job = data.job,
            activityRemaining = data.activityRemaining,
            activityReward = data.activityReward,
            staff = data.staff,
            avatar = data.avatar,
            name = data.name
        })
    end)
end, false)

RegisterCommand('-showScoreboard', function()
    scoreboardOpen = false
    SendNUIMessage({ action = "close" })
end, false)

RegisterKeyMapping('+showScoreboard', 'Show Scoreboard', 'keyboard', 'F10')

RegisterNetEvent('leon:activityRewardNotify')
AddEventHandler('leon:activityRewardNotify', function()
    ESX.ShowNotification("You received activity reward")
end)