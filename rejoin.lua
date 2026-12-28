local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer

-- Rejoin server hiện tại
TeleportService:Teleport(game.PlaceId, player)