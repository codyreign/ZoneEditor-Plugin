-- ZoneMusicController (after API update)

local TweenService = game:GetService("TweenService")
local Zones = require(game:GetService("ReplicatedStorage"):WaitForChild("ZoneEditor"):WaitForChild("Zones"))

local FADE_TIME = 1.5
local MAX_VOLUME = 0.6

local active = {}

local function fade(sound, volume)
	TweenService:Create(
		sound,
		TweenInfo.new(FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Volume = volume }
	):Play()
end

local function stop(player)
	local sound = active[player]
	if not sound then return end
	fade(sound, 0)
	task.delay(FADE_TIME, function()
		sound:Destroy()
	end)
	active[player] = nil
end

local function play(player, assetId)
	if not assetId or assetId == "" then
		stop(player)
		return
	end

	stop(player)

	local sound = Instance.new("Sound")
	sound.SoundId = assetId
	sound.Volume = 0
	sound.Looped = true
	sound.Parent = player:WaitForChild("PlayerGui")

	sound:Play()
	fade(sound, MAX_VOLUME)

	active[player] = sound
end

-- ✨ This is now the *entire* integration
Zones:PlayerEnterZone(function(player, zoneData)
	play(player, zoneData.Attributes.Music)
end)

Zones:PlayerLeaveZone(function(player)
	stop(player)
end)

Zones:StartTrackingPlayers({ exclusive = true })
