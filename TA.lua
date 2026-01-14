local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local REQUIRED_LEVEL = 5
local BASE_COOLDOWN = 1.2
local RANGE = 25
local DAMAGE = 10

-- cari musuh terdekat (NPC)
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

-- auto attack loop
RunService.Heartbeat:Connect(function()
    for _, player in pairs(Players:GetPlayers()) do
        local char = player.Character
        if not char or not char:FindFirstChild("Humanoid") then continue end

        local level = player.leaderstats.Level.Value
        if level < REQUIRED_LEVEL then continue end

        if not char:GetAttribute("LastAttack") then
            char:SetAttribute("LastAttack", 0)
        end

        -- fast attack scaling
        local cooldown = math.clamp(
            BASE_COOLDOWN - (level * 0.03),
            0.2,
            BASE_COOLDOWN
        )

        if tick() - char:GetAttribute("LastAttack") < cooldown then
            continue
        end

        local enemy = getNearestEnemy(char)
        if enemy then
            char:SetAttribute("LastAttack", tick())

            -- AIM (menghadap musuh)
            char.HumanoidRootPart.CFrame =
                CFrame.lookAt(
                    char.HumanoidRootPart.Position,
                    enemy.HumanoidRootPart.Position
                )

            -- DAMAGE
            enemy.Humanoid:TakeDamage(DAMAGE + level * 2)
        end
    end
end)
