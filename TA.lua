local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local event = game.ReplicatedStorage.AutoAttackEvent

local REQUIRED_LEVEL = 5
local RANGE = 25
local BASE_COOLDOWN = 1.2
local DAMAGE = 10

local activePlayers = {}

-- cari musuh terdekat
local function getNearestEnemy(character)
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local nearest, dist = nil, RANGE
    for _, npc in pairs(workspace:GetChildren()) do
        if npc:FindFirstChild("Humanoid") and npc ~= character then
            local hrp = npc:FindFirstChild("HumanoidRootPart")
            if hrp and npc.Humanoid.Health > 0 then
                local d = (root.Position - hrp.Position).Magnitude
                if d < dist then
                    dist = d
                    nearest = npc
                end
            end
        end
    end
    return nearest
end

-- ON / OFF dari GUI
event.OnServerEvent:Connect(function(player, state)
    if player.leaderstats.Level.Value < REQUIRED_LEVEL then return end
    activePlayers[player] = state
end)

-- loop auto attack
RunService.Heartbeat:Connect(function()
    for player, enabled in pairs(activePlayers) do
        if not enabled then continue end

        local char = player.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then continue end

        local level = player.leaderstats.Level.Value
        local cooldown = math.clamp(BASE_COOLDOWN - (level * 0.03), 0.25, BASE_COOLDOWN)

        char:SetAttribute("LastAttack", char:GetAttribute("LastAttack") or 0)
        if tick() - char:GetAttribute("LastAttack") < cooldown then continue end

        local enemy = getNearestEnemy(char)
        if enemy then
            char:SetAttribute("LastAttack", tick())

            -- AIM
            char.HumanoidRootPart.CFrame =
                CFrame.lookAt(char.HumanoidRootPart.Position, enemy.HumanoidRootPart.Position)

            -- DAMAGE
            enemy.Humanoid:TakeDamage(DAMAGE + level * 2)
        end
    end
end)

Players.PlayerRemoving:Connect(function(p)
    activePlayers[p] = nil
end)
